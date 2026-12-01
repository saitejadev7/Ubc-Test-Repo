class ProductivityStats {
  final int tasksCompletedThisWeek;
  final int tasksCompletedPreviousWeek;
  final double avgCompletionTimeHours;
  final double overdueRate;
  final int streakDays;
  final Map<String, int> dailyCompletionCounts;
  final Map<String, int> taskCategories;
  final List<int> completionCountsThisWeek;
  final List<int> completionCountsPreviousWeek;
  final String periodStart;

  const ProductivityStats({
    required this.tasksCompletedThisWeek,
    required this.tasksCompletedPreviousWeek,
    required this.avgCompletionTimeHours,
    required this.overdueRate,
    required this.streakDays,
    required this.dailyCompletionCounts,
    required this.taskCategories,
    required this.completionCountsThisWeek,
    required this.completionCountsPreviousWeek,
    required this.periodStart,
  });

  factory ProductivityStats.fromJson(Map<String, dynamic> json) {
    Map<String, int> parseCountMap(dynamic map) {
      if (map is! Map) return {};
      return map.map((k, v) => MapEntry(k.toString(), (v as num?)?.toInt() ?? 0));
    }

    List<int> parseCountList(dynamic list) {
      if (list is! List) return [];
      return list.map((e) => (e as num?)?.toInt() ?? 0).toList();
    }

    return ProductivityStats(
      tasksCompletedThisWeek: (json['tasks_completed_this_week'] as num?)?.toInt() ?? 0,
      tasksCompletedPreviousWeek: (json['tasks_completed_previous_week'] as num?)?.toInt() ?? 0,
      avgCompletionTimeHours: (json['avg_completion_time_hours'] as num?)?.toDouble() ?? 0.0,
      overdueRate: (json['overdue_rate'] as num?)?.toDouble() ?? 0.0,
      streakDays: (json['streak_days'] as num?)?.toInt() ?? 0,
      dailyCompletionCounts: parseCountMap(json['daily_completion_counts']),
      taskCategories: parseCountMap(json['task_categories']),
      completionCountsThisWeek: parseCountList(json['completion_counts_this_week']),
      completionCountsPreviousWeek: parseCountList(json['completion_counts_previous_week']),
      periodStart: json['period_start']?.toString() ?? '',
    );
  }
}