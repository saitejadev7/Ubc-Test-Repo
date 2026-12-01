class ProductivityGoal {
  final String id;
  final String title;
  final String type; // 'tasks_completed' | 'streak' | 'category_focus' | 'on_time_rate' | 'project_completion'
  final double targetValue;
  final String? cadence; // 'daily' | 'weekly'
  final String? category;
  final String? projectId;
  final String deadline;
  final double? manualContribution;
  final String? createdAt;

  const ProductivityGoal({
    required this.id,
    required this.title,
    required this.type,
    required this.targetValue,
    this.cadence,
    this.category,
    this.projectId,
    required this.deadline,
    this.manualContribution,
    this.createdAt,
  });

  factory ProductivityGoal.fromJson(Map<String, dynamic> json) {
    return ProductivityGoal(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      type: json['type']?.toString() ?? 'tasks_completed',
      targetValue: (json['targetValue'] ?? json['target_value'] as num?)?.toDouble() ?? 0.0,
      cadence: json['cadence']?.toString(),
      category: json['category']?.toString(),
      projectId: json['projectId']?.toString() ?? json['project_id']?.toString(),
      deadline: json['deadline']?.toString() ?? '',
      manualContribution: (json['manualContribution'] ?? json['manual_contribution'] as num?)?.toDouble(),
      createdAt: json['createdAt']?.toString() ?? json['created_at']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'type': type,
    'targetValue': targetValue,
    'cadence': cadence,
    'category': category,
    'projectId': projectId,
    'deadline': deadline,
    'manualContribution': manualContribution,
    'createdAt': createdAt,
  };

  ProductivityGoal copyWith({
    String? title,
    double? targetValue,
    String? deadline,
    String? cadence,
    double? manualContribution,
  }) {
    return ProductivityGoal(
      id: id,
      title: title ?? this.title,
      type: type,
      targetValue: targetValue ?? this.targetValue,
      cadence: cadence ?? this.cadence,
      category: category,
      projectId: projectId,
      deadline: deadline ?? this.deadline,
      manualContribution: manualContribution ?? this.manualContribution,
      createdAt: createdAt,
    );
  }
}

class GoalSuggestion {
  final String title;
  final String type;
  final double targetValue;
  final String? cadence;
  final String? category;
  final String? projectId;
  final String rationale;

  const GoalSuggestion({
    required this.title,
    required this.type,
    required this.targetValue,
    this.cadence,
    this.category,
    this.projectId,
    required this.rationale,
  });

  factory GoalSuggestion.fromJson(Map<String, dynamic> json) {
    return GoalSuggestion(
      title: json['title']?.toString() ?? '',
      type: json['type']?.toString() ?? 'tasks_completed',
      targetValue: (json['target_value'] as num?)?.toDouble() ?? 0.0,
      cadence: json['cadence']?.toString(),
      category: json['category']?.toString(),
      projectId: json['project_id']?.toString(),
      rationale: json['rationale']?.toString() ?? '',
    );
  }
}