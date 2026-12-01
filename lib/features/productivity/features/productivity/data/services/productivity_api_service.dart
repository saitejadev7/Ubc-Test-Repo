import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../../../../../core/config/backend_url.dart';
import '../models/productivity_project.dart';
import '../models/productivity_task.dart';
import '../models/productivity_stats.dart';
import '../models/productivity_goal.dart';
import '../models/due_reminder.dart';
import '../models/persona_payload.dart';

class ProductivityApiService {
  static const String _urlOverride = String.fromEnvironment('PRODUCTIVITY_API_URL');

  static String get baseUrl => resolveBackendUrl(8001, override: _urlOverride);

  static const Duration _timeout = Duration(seconds: 5);
  final http.Client _client;

  ProductivityApiService({http.Client? client}) : _client = client ?? http.Client();

  Map<String, String> get _headers => {'Content-Type': 'application/json'};

  Future<http.Response> _safeGet(Uri uri) async {
    try {
      return await _client.get(uri, headers: _headers).timeout(_timeout);
    } catch (_) {
      throw Exception('Backend unreachable at ${uri.host}:${uri.port}');
    }
  }

  Future<http.Response> _safePost(Uri uri, Map<String, dynamic> body) async {
    try {
      return await _client.post(uri, headers: _headers, body: jsonEncode(body)).timeout(_timeout);
    } catch (_) {
      throw Exception('Backend unreachable at ${uri.host}:${uri.port}');
    }
  }

  Future<http.Response> _safePut(Uri uri, Map<String, dynamic> body) async {
    try {
      return await _client.put(uri, headers: _headers, body: jsonEncode(body)).timeout(_timeout);
    } catch (_) {
      throw Exception('Backend unreachable at ${uri.host}:${uri.port}');
    }
  }

  Future<http.Response> _safeDelete(Uri uri) async {
    try {
      return await _client.delete(uri, headers: _headers).timeout(_timeout);
    } catch (_) {
      throw Exception('Backend unreachable at ${uri.host}:${uri.port}');
    }
  }

  // ── Projects ─────────────────────────────────────────────────────────────

  Future<List<ProductivityProject>> fetchProjects() async {
    final response = await _safeGet(Uri.parse('$baseUrl/productivity/projects'));
    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((e) => ProductivityProject.fromJson(e)).toList();
    }
    return [];
  }

  Future<ProductivityProject> createProject({
    required String name,
    String? description,
    String? dueDate,
  }) async {
    final body = {
      'name': name,
      if (description != null) 'description': description,
      if (dueDate != null) 'due_date': dueDate,
    };
    final response = await _safePost(Uri.parse('$baseUrl/productivity/projects'), body);
    if (response.statusCode == 200 || response.statusCode == 201) {
      return ProductivityProject.fromJson(jsonDecode(response.body));
    }
    throw Exception('Failed to create project');
  }

  Future<ProductivityProject> updateProject(
    String id, {
    String? name,
    String? description,
    String? dueDate,
  }) async {
    final body = {
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (dueDate != null) 'due_date': dueDate,
    };
    final response = await _safePut(Uri.parse('$baseUrl/productivity/projects/$id'), body);
    if (response.statusCode == 200) {
      return ProductivityProject.fromJson(jsonDecode(response.body));
    }
    throw Exception('Failed to update project');
  }

  Future<void> deleteProject(String id) async {
    await _safeDelete(Uri.parse('$baseUrl/productivity/projects/$id'));
  }

  // ── Tasks ────────────────────────────────────────────────────────────────

  Future<List<ProductivityTask>> fetchTasks({
    String? projectId,
    String? status,
    String? category,
  }) async {
    final uri = Uri.parse('$baseUrl/productivity/tasks').replace(
      queryParameters: {
        if (projectId != null) 'project_id': projectId,
        if (status != null) 'status': status,
        if (category != null) 'category': category,
      },
    );
    final response = await _safeGet(uri);
    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((e) => ProductivityTask.fromJson(e)).toList();
    }
    return [];
  }

  Future<List<ProductivityTask>> createTask({
    required String title,
    required String projectId,
    String? description,
    String category = 'General',
    String? dueDate,
    String? startDate,
    String recurrence = 'None',
  }) async {
    final body = {
      'title': title,
      'project_id': projectId,
      if (description != null) 'description': description,
      'category': category,
      if (dueDate != null) 'due_date': dueDate,
      if (startDate != null) 'start_date': startDate,
      'recurrence': recurrence,
    };
    final response = await _safePost(Uri.parse('$baseUrl/productivity/tasks'), body);
    if (response.statusCode == 200 || response.statusCode == 201) {
      final data = jsonDecode(response.body);
      final List raw = data['tasks'] ?? [];
      return raw.map((e) => ProductivityTask.fromJson(e)).toList();
    }
    throw Exception('Failed to create task');
  }

  Future<ProductivityTask> updateTask(
    String id, {
    String? title,
    String? description,
    String? status,
    String? category,
    String? dueDate,
  }) async {
    final body = {
      if (title != null) 'title': title,
      if (description != null) 'description': description,
      if (status != null) 'status': status,
      if (category != null) 'category': category,
      if (dueDate != null) 'due_date': dueDate,
    };
    final response = await _safePut(Uri.parse('$baseUrl/productivity/tasks/$id'), body);
    if (response.statusCode == 200) {
      return ProductivityTask.fromJson(jsonDecode(response.body));
    }
    throw Exception('Failed to update task');
  }

  Future<ProductivityTask> completeTask(String id) async {
    final response = await _safePost(Uri.parse('$baseUrl/productivity/tasks/$id/complete'), {});
    if (response.statusCode == 200) {
      return ProductivityTask.fromJson(jsonDecode(response.body));
    }
    throw Exception('Failed to complete task');
  }

  Future<List<String>> deleteTask(String id, {bool series = false}) async {
    final uri = Uri.parse('$baseUrl/productivity/tasks/$id').replace(
      queryParameters: {'series': series.toString()},
    );
    final response = await _safeDelete(uri);
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List deleted = data['deleted_ids'] ?? [];
      return deleted.map((e) => e.toString()).toList();
    }
    return [id];
  }

  // ── Reminders ────────────────────────────────────────────────────────────

  Future<List<DueReminder>> fetchDueReminders() async {
    try {
      final response = await _safeGet(Uri.parse('$baseUrl/productivity/reminders/due'));
      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        return data.map((e) => DueReminder.fromJson(e)).toList();
      }
    } catch (_) {}
    return [];
  }

  Future<void> createReminder(String taskId, String option) async {
    try {
      await _safePost(Uri.parse('$baseUrl/productivity/reminders'), {'task_id': taskId, 'option': option});
    } catch (_) {}
  }

  Future<void> dismissReminder(String id) async {
    try {
      await _safePost(Uri.parse('$baseUrl/productivity/reminders/$id/dismiss'), {});
    } catch (_) {}
  }

  // ── Stats, Insights & Chat ───────────────────────────────────────────────

  Future<ProductivityStats> fetchStats() async {
    final response = await _safeGet(Uri.parse('$baseUrl/productivity/stats'));
    if (response.statusCode == 200) {
      return ProductivityStats.fromJson(jsonDecode(response.body));
    }
    throw Exception('Failed to fetch stats');
  }

  Future<Map<String, dynamic>> fetchInsights() async {
    final response = await _safeGet(Uri.parse('$baseUrl/productivity/insights'));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return {
        'insight': data['insight']?.toString() ?? '',
        'stats': ProductivityStats.fromJson(data['stats'] ?? {}),
      };
    }
    throw Exception('Failed to fetch insights');
  }

  Future<String?> fetchWellbeingNotification() async {
    try {
      final response = await _safeGet(Uri.parse('$baseUrl/productivity/wellbeing-notification'));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final msg = data['message']?.toString();
        if (msg != null &&
            !msg.startsWith('Notification generation failed') &&
            !msg.startsWith('No well-being data')) {
          return msg;
        }
      }
    } catch (_) {}
    return null;
  }

  Future<List<GoalSuggestion>> fetchGoalSuggestions() async {
    try {
      final response = await _safePost(Uri.parse('$baseUrl/productivity/goals/suggest'), {});
      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        return data.map((e) => GoalSuggestion.fromJson(e)).toList();
      }
    } catch (_) {}
    return [];
  }

  Future<String> sendProductivityChat(String question) async {
    final response = await _safePost(Uri.parse('$baseUrl/productivity/chat'), {'question': question});
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['answer']?.toString() ?? '';
    }
    throw Exception('Elly is currently unreachable');
  }

  // ── Persona & Demo Seed ──────────────────────────────────────────────────

  Future<void> savePersona(PersonaPayload payload) async {
    await _safePost(Uri.parse('$baseUrl/productivity/persona'), payload.toJson());
  }

  Future<int> loadDemoProductivityData() async {
    try {
      final response = await _safePost(Uri.parse('$baseUrl/productivity/load-demo'), {});
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return (data['tasks_created'] as num?)?.toInt() ?? 0;
      }
    } catch (_) {}
    return 0;
  }
}