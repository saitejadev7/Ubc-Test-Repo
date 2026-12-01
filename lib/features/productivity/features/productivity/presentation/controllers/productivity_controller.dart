import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../data/models/productivity_project.dart';
import '../../data/models/productivity_task.dart';
import '../../data/models/productivity_stats.dart';
import '../../data/models/due_reminder.dart';
import '../../data/models/chat_message.dart';
import '../../data/services/productivity_api_service.dart';
import '../../../../core/utils/date_helpers.dart';
import 'goals_controller.dart';

class ProductivityController extends ChangeNotifier {
  final ProductivityApiService _api;

  // Primary Data
  List<ProductivityProject> _projects = [];
  List<ProductivityTask> _tasks = [];
  ProductivityStats? _stats;
  String? _wellbeingMessage;

  // View & Filter State
  DateTime _selectedDate = DateTime.now();
  bool _isLoading = true;
  String? _errorMessage;
  String? _busyTaskId;
  String? _busyProjectId;

  // AI & Chat State
  String? _insight;
  bool _isInsightLoading = false;
  String? _insightError;
  final List<ChatMessage> _chatMessages = [];
  bool _isChatSending = false;

  // Reminders & Background Polling
  Timer? _reminderTimer;
  List<DueReminder> _activeReminders = [];
  final Set<String> _seenReminderIds = {};

  ProductivityController({ProductivityApiService? api})
      : _api = api ?? ProductivityApiService() {
    loadAll();
    startReminderPolling();
  }

  // ── Getters ───────────────────────────────────────────────────────────────

  List<ProductivityProject> get projects => List.unmodifiable(_projects);
  List<ProductivityTask> get tasks => List.unmodifiable(_tasks);
  ProductivityStats? get stats => _stats;
  String? get wellbeingMessage => _wellbeingMessage;
  DateTime get selectedDate => _selectedDate;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get busyTaskId => _busyTaskId;
  String? get busyProjectId => _busyProjectId;

  String? get insight => _insight;
  bool get isInsightLoading => _isInsightLoading;
  String? get insightError => _insightError;
  List<ChatMessage> get chatMessages => List.unmodifiable(_chatMessages);
  bool get isChatSending => _isChatSending;
  List<DueReminder> get activeReminders => List.unmodifiable(_activeReminders);

  // ── Task Filtering Selectors ──────────────────────────────────────────────

  /// Tasks scheduled for the currently selected date, sorted chronologically.
  List<ProductivityTask> get tasksForSelectedDate {
    return _tasks.where((t) {
      final due = DateHelpers.parseApiDate(t.dueDate);
      return due != null && DateHelpers.isSameDay(due, _selectedDate);
    }).toList()
      ..sort((a, b) {
        final da = DateHelpers.parseApiDate(a.dueDate)?.millisecondsSinceEpoch ?? 0;
        final db = DateHelpers.parseApiDate(b.dueDate)?.millisecondsSinceEpoch ?? 0;
        return da.compareTo(db);
      });
  }

  /// Undated backlog tasks, visible only on Today's timeline view.
  List<ProductivityTask> get undatedBacklog {
    final isToday = DateHelpers.isSameDay(_selectedDate, DateTime.now());
    if (!isToday) return [];
    return _tasks.where((t) => t.dueDate == null || t.dueDate!.isEmpty).toList();
  }

  /// Groups tasks by project ID for the ProjectList view.
  Map<String, List<ProductivityTask>> get tasksByProject {
    final map = <String, List<ProductivityTask>>{};
    for (final task in _tasks) {
      map.putIfAbsent(task.projectId, () => []).add(task);
    }
    for (final list in map.values) {
      list.sort((a, b) {
        final da = DateHelpers.parseApiDate(a.dueDate)?.millisecondsSinceEpoch ?? double.maxFinite.toInt();
        final db = DateHelpers.parseApiDate(b.dueDate)?.millisecondsSinceEpoch ?? double.maxFinite.toInt();
        return da.compareTo(db);
      });
    }
    return map;
  }

  // ── Data Orchestration ────────────────────────────────────────────────────

  /// Concurrent load of projects, tasks, stats, and wellbeing banner.
  Future<void> loadAll() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _api.fetchProjects(),
        _api.fetchTasks(),
        _api.fetchStats(),
        _api.fetchWellbeingNotification(),
      ]);

      _projects = results[0] as List<ProductivityProject>;
      _tasks = results[1] as List<ProductivityTask>;
      _stats = results[2] as ProductivityStats;
      _wellbeingMessage = results[3] as String?;
    } catch (_) {
      _errorMessage = "Couldn't reach the backend — is it running on port 8001?";
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setSelectedDate(DateTime date) {
    _selectedDate = date;
    notifyListeners();
  }

  void shiftDate(int days) {
    _selectedDate = _selectedDate.add(Duration(days: days));
    notifyListeners();
  }

  void dismissWellbeing() {
    _wellbeingMessage = null;
    notifyListeners();
  }

  // ── Status Cycling & Task CRUD ────────────────────────────────────────────

  static const Map<String, String> nextStatusMap = {
    'Todo': 'Doing',
    'Doing': 'Done',
    'Done': 'Todo',
  };

  /// Cycles status: Todo -> Doing -> Done -> Todo.
  Future<void> cycleTaskStatus(ProductivityTask task) async {
    final next = nextStatusMap[task.status] ?? 'Todo';
    _busyTaskId = task.id;
    notifyListeners();

    try {
      if (next == 'Done') {
        await _api.completeTask(task.id);
      } else {
        await _api.updateTask(task.id, status: next);
      }
      await loadAll();
    } finally {
      _busyTaskId = null;
      notifyListeners();
    }
  }

  Future<void> createTask({
    required String title,
    required String projectId,
    String? description,
    String category = 'General',
    String? dueDate,
    String? startDate,
    String recurrence = 'None',
    String? reminderOption,
  }) async {
    final createdList = await _api.createTask(
      title: title,
      projectId: projectId,
      description: description,
      category: category,
      dueDate: dueDate,
      startDate: startDate,
      recurrence: recurrence,
    );

    if (reminderOption != null && reminderOption.isNotEmpty) {
      await Future.wait(
        createdList.map((t) => _api.createReminder(t.id, reminderOption)),
      );
    }
    await loadAll();
  }

  Future<void> updateTask(
    String id, {
    String? title,
    String? description,
    String? status,
    String? category,
    String? dueDate,
    String? reminderOption,
  }) async {
    await _api.updateTask(
      id,
      title: title,
      description: description,
      status: status,
      category: category,
      dueDate: dueDate,
    );
    if (reminderOption != null && reminderOption.isNotEmpty) {
      await _api.createReminder(id, reminderOption);
    }
    await loadAll();
  }

  /// Deletes task. If series is true, deletes all recurring occurrences.
  Future<void> deleteTask(String id, {bool series = false}) async {
    _busyTaskId = id;
    notifyListeners();
    try {
      await _api.deleteTask(id, series: series);
      await loadAll();
    } finally {
      _busyTaskId = null;
      notifyListeners();
    }
  }

  // ── Project CRUD ──────────────────────────────────────────────────────────

  Future<void> createProject({
    required String name,
    String? description,
    String? dueDate,
  }) async {
    await _api.createProject(name: name, description: description, dueDate: dueDate);
    await loadAll();
  }

  Future<void> updateProject(
    String id, {
    String? name,
    String? description,
    String? dueDate,
  }) async {
    await _api.updateProject(id, name: name, description: description, dueDate: dueDate);
    await loadAll();
  }

  Future<void> deleteProject(String id) async {
    _busyProjectId = id;
    notifyListeners();
    try {
      await _api.deleteProject(id);
      await loadAll();
    } finally {
      _busyProjectId = null;
      notifyListeners();
    }
  }

  // ── Background Polling for Reminders ──────────────────────────────────────

  void startReminderPolling() {
    _pollReminders();
    _reminderTimer?.cancel();
    _reminderTimer = Timer.periodic(const Duration(seconds: 60), (_) => _pollReminders());
  }

  Future<void> _pollReminders() async {
    try {
      final due = await _api.fetchDueReminders();
      final fresh = due.where((r) => !_seenReminderIds.contains(r.id)).toList();

      if (fresh.isNotEmpty) {
        final activeMap = {for (var r in _activeReminders) r.id: r};
        for (final r in fresh) {
          activeMap[r.id] = r;
        }
        _activeReminders = activeMap.values.toList();
        notifyListeners();
      }
    } catch (_) {
      // Backend temporarily unreachable — silence periodic polling logs
    }
  }

  Future<void> dismissReminder(DueReminder reminder) async {
    _activeReminders.removeWhere((r) => r.id == reminder.id);
    _seenReminderIds.add(reminder.id);
    notifyListeners();
    try {
      await _api.dismissReminder(reminder.id);
    } catch (_) {}
  }

  // ── AI Insights & Ask Elly Chat ───────────────────────────────────────────

  Future<void> loadInsights() async {
    _isInsightLoading = true;
    _insightError = null;
    notifyListeners();

    try {
      final res = await _api.fetchInsights();
      _insight = res['insight'] as String;
      _stats = res['stats'] as ProductivityStats;
    } catch (_) {
      _insightError = "Couldn't generate an insight — check the backend and GROQ_API_KEY.";
    } finally {
      _isInsightLoading = false;
      notifyListeners();
    }
  }

  Future<void> askElly(String question, GoalsController goalsController) async {
    final q = question.trim();
    if (q.isEmpty || _isChatSending) return;

    final userMsg = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      role: MessageRole.user,
      text: q,
    );
    _chatMessages.add(userMsg);

    final assistantMsgId = '${DateTime.now().millisecondsSinceEpoch}_elly';
    final loadingMsg = ChatMessage(
      id: assistantMsgId,
      role: MessageRole.assistant,
      text: '',
      state: MessageState.loading,
    );
    _chatMessages.add(loadingMsg);
    _isChatSending = true;
    notifyListeners();

    // Inject goal context exactly as React's summarizeProductivityGoal did
    final goalSummaries = goalsController.goals
        .map((g) => goalsController.summarizeGoal(g, _stats, _tasks))
        .join('; ');
    final fullPrompt = goalSummaries.isNotEmpty
        ? '$q\n\nMy current productivity goals: $goalSummaries'
        : q;

    try {
      final answer = await _api.sendProductivityChat(fullPrompt);
      final index = _chatMessages.indexWhere((m) => m.id == assistantMsgId);
      if (index != -1) {
        _chatMessages[index] = ChatMessage(
          id: assistantMsgId,
          role: MessageRole.assistant,
          text: answer,
          state: MessageState.done,
        );
      }
    } catch (_) {
      final index = _chatMessages.indexWhere((m) => m.id == assistantMsgId);
      if (index != -1) {
        _chatMessages[index] = ChatMessage(
          id: assistantMsgId,
          role: MessageRole.assistant,
          text: '',
          state: MessageState.error,
          error: "Elly couldn't respond — is the backend running on port 8001?",
        );
      }
    } finally {
      _isChatSending = false;
      notifyListeners();
    }
  }

  void clearChat() {
    _chatMessages.clear();
    notifyListeners();
  }

  @override
  void dispose() {
    _reminderTimer?.cancel();
    super.dispose();
  }
}