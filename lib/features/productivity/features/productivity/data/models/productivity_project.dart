class ProductivityProject {
  final String id;
  final String userId;
  final String name;
  final String? description;
  final String? dueDate;
  final String? createdAt;

  const ProductivityProject({
    required this.id,
    required this.userId,
    required this.name,
    this.description,
    this.dueDate,
    this.createdAt,
  });

  factory ProductivityProject.fromJson(Map<String, dynamic> json) {
    return ProductivityProject(
      id: json['id']?.toString() ?? '',
      userId: json['user_id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString(),
      dueDate: json['due_date']?.toString(),
      createdAt: json['created_at']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'user_id': userId,
    'name': name,
    'description': description,
    'due_date': dueDate,
    'created_at': createdAt,
  };
}