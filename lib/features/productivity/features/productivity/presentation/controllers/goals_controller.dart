import 'package:flutter/foundation.dart';
import '../../data/models/productivity_goal.dart';
import '../../data/models/productivity_stats.dart';
import '../../data/models/productivity_task.dart';
import '../../data/services/productivity_api_service.dart';
import '../../../../core/utils/date_helpers.dart';

class GoalsController extends ChangeNotifier {
  final ProductivityApiService _api;

  List<ProductivityGoal> _goals = [];
  List<GoalSuggestion>? _suggestions;
  bool _isSuggesting = false;

  GoalsController({ProductivityApiService? api})
      : _api = api ?? ProductivityApiService();

  List<ProductivityGoal> get goals => List.unmodifiable(_goals);
  List<GoalSuggestion>? get suggestions => _suggestions;
  bool get isSuggesting => _isSuggesting;

  // ── Goal Labels & Units ───────────────────────────────────────────────────

  static const Map<String, String> typeLabels = {
    'tasks_completed': 'Tasks Done',
    'streak': 'Streak',
    'category_focus': 'Category Focus',
    'on_time_rate': 'On-Time Rate',
    'project_completion': 'Project Progress',
  };

  static const Map<String, String> targetUnits = {
    'tasks_completed': 'tasks',
    'streak': 'days',
    'category_focus': 'tasks',
    'on_time_rate': '%',
    'project_completion': '%',
  };

  // ── Goal Progress Calculation Engine ──────────────────────────────────────

  /// Calculates the beginning of the evaluation period (Daily or Monday of Weekly).
  static DateTime startOfPeriod(String cadence) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    if (cadence == 'daily') return today;

    // In Dart DateTime, Monday is 1 and Sunday is 7
    final offset = now.weekday - 1;
    return today.subtract(Duration(days: offset));
  }

  /// Derives live numerical progress for any goal from tasks and stats.
  double computeProgress(
    ProductivityGoal goal,
    ProductivityStats? stats,
    List<ProductivityTask> tasks,
  ) {
    final manual = goal.manualContribution ?? 0.0;
    if (stats == null) return manual;

    if (goal.type == 'streak') {
      return stats.streakDays.toDouble() + manual;
    }

    if (goal.type == 'on_time_rate') {
      final actual = stats.overdueRate * 100;
      final diff = goal.targetValue - actual;
      return (diff > 0 ? diff : 0.0) + manual;
    }

    if (goal.type == 'project_completion') {
      final projectTasks = tasks.where((t) => t.projectId == goal.projectId).toList();
      if (projectTasks.isEmpty) return manual;
      final done = projectTasks.where((t) => t.status == 'Done').length;
      return ((done / projectTasks.length) * 100).roundToDouble() + manual;
    }

    // tasks_completed / category_focus
    final since = startOfPeriod(goal.cadence ?? 'weekly');
    final completed = tasks.where((t) {
      if (t.status != 'Done') return false;
      final at = DateHelpers.parseApiDate(t.completionDate);
      if (at == null || at.isBefore(since)) return false;
      return goal.type == 'category_focus' ? t.category == goal.category : true;
    }).length;

    return completed.toDouble() + manual;
  }

  /// Calculates progress percentage (clamped between 0 and 100).
  int computePercentage(
    ProductivityGoal goal,
    ProductivityStats? stats,
    List<ProductivityTask> tasks,
  ) {
    if (goal.targetValue <= 0) return 0;
    final current = computeProgress(goal, stats, tasks);
    final pct = ((current / goal.targetValue) * 100).round();
    return pct.clamp(0, 100);
  }

  /// Summarizes a goal as a prompt line for Ask Elly AI.
  String summarizeGoal(
    ProductivityGoal goal,
    ProductivityStats? stats,
    List<ProductivityTask> tasks,
  ) {
    final pct = computePercentage(goal, stats, tasks);
    final unit = targetUnits[goal.type] ?? '';
    final label = typeLabels[goal.type] ?? goal.type;
    final cadence = goal.cadence != null ? ' per ${goal.cadence}' : '';
    return '$label ${goal.targetValue.toInt()}$unit$cadence, $pct% there, deadline ${goal.deadline}';
  }

  // ── Goal Actions ──────────────────────────────────────────────────────────

  void addGoal(ProductivityGoal goal) {
    _goals.insert(0, goal);
    notifyListeners();
  }

  void updateGoal(String id, {
    String? title,
    double? targetValue,
    String? deadline,
    String? cadence,
    double? manualContribution,
  }) {
    final index = _goals.indexWhere((g) => g.id == id);
    if (index != -1) {
      _goals[index] = _goals[index].copyWith(
        title: title,
        targetValue: targetValue,
        deadline: deadline,
        cadence: cadence,
        manualContribution: manualContribution,
      );
      notifyListeners();
    }
  }

  void logManualContribution(String id, double delta) {
    final index = _goals.indexWhere((g) => g.id == id);
    if (index != -1) {
      final current = _goals[index].manualContribution ?? 0.0;
      _goals[index] = _goals[index].copyWith(
        manualContribution: current + delta,
      );
      notifyListeners();
    }
  }

  void deleteGoal(String id) {
    _goals.removeWhere((g) => g.id == id);
    notifyListeners();
  }

  // ── AI Goal Suggestions ───────────────────────────────────────────────────

  Future<void> loadSuggestions() async {
    _isSuggesting = true;
    notifyListeners();
    try {
      _suggestions = await _api.fetchGoalSuggestions();
    } catch (_) {
      _suggestions = [];
    } finally {
      _isSuggesting = false;
      notifyListeners();
    }
  }

  void dismissSuggestions() {
    _suggestions = null;
    notifyListeners();
  }

  void acceptSuggestion(GoalSuggestion suggestion) {
    final now = DateTime.now();
    final deadlineDate = now.add(
      Duration(days: suggestion.cadence == 'daily' ? 1 : 7),
    );
    final deadline = DateHelpers.toDateInputValue(deadlineDate);

    final goal = ProductivityGoal(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: suggestion.title,
      type: suggestion.type,
      targetValue: suggestion.targetValue,
      cadence: suggestion.cadence,
      category: suggestion.category,
      projectId: suggestion.projectId,
      deadline: deadline,
      createdAt: DateTime.now().toIso8601String(),
    );

    addGoal(goal);
    _suggestions?.removeWhere((s) => s.title == suggestion.title);
    if (_suggestions != null && _suggestions!.isEmpty) {
      _suggestions = null;
    }
    notifyListeners();
  }
}