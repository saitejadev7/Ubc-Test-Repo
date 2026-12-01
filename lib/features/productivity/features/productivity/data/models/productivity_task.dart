class ProductivityTask {
  final String id;
  final String userId;
  final String projectId;
  final String title;
  final String? description;
  final String status; // 'Todo' | 'Doing' | 'Done'
  final String category;
  final String? dueDate;
  final String? startDate;
  final String? creationDate;
  final String? completionDate;
  final String? recurrenceGroupId;
  final String? createdAt;

  const ProductivityTask({
    required this.id,
    required this.userId,
    required this.projectId,
    required this.title,
    this.description,
    required this.status,
    required this.category,
    this.dueDate,
    this.startDate,
    this.creationDate,
    this.completionDate,
    this.recurrenceGroupId,
    this.createdAt,
  });

  factory ProductivityTask.fromJson(Map<String, dynamic> json) {
    return ProductivityTask(
      id: json['id']?.toString() ?? '',
      userId: json['user_id']?.toString() ?? '',
      projectId: json['project_id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString(),
      status: json['status']?.toString() ?? 'Todo',
      category: json['category']?.toString() ?? 'General',
      dueDate: json['due_date']?.toString(),
      startDate: json['start_date']?.toString(),
      creationDate: json['creation_date']?.toString(),
      completionDate: json['completion_date']?.toString(),
      recurrenceGroupId: json['recurrence_group_id']?.toString(),
      createdAt: json['created_at']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'user_id': userId,
    'project_id': projectId,
    'title': title,
    'description': description,
    'status': status,
    'category': category,
    'due_date': dueDate,
    'start_date': startDate,
    'creation_date': creationDate,
    'completion_date': completionDate,
    'recurrence_group_id': recurrenceGroupId,
    'created_at': createdAt,
  };

  ProductivityTask copyWith({
    String? title,
    String? description,
    String? status,
    String? category,
    String? dueDate,
  }) {
    return ProductivityTask(
      id: id,
      userId: userId,
      projectId: projectId,
      title: title ?? this.title,
      description: description ?? this.description,
      status: status ?? this.status,
      category: category ?? this.category,
      dueDate: dueDate ?? this.dueDate,
      startDate: startDate,
      creationDate: creationDate,
      completionDate: completionDate,
      recurrenceGroupId: recurrenceGroupId,
      createdAt: createdAt,
    );
  }
}