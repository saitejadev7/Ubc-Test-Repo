class DueReminder {
  final String id;
  final String userId;
  final String taskId;
  final String option; // '5 Minutes' | '10 Minutes' | '30 Minutes' | '1 Hour'
  final String? remindAt;
  final bool dismissed;
  final String? taskTitle;
  final String? taskDueDate;

  const DueReminder({
    required this.id,
    required this.userId,
    required this.taskId,
    required this.option,
    this.remindAt,
    required this.dismissed,
    this.taskTitle,
    this.taskDueDate,
  });

  factory DueReminder.fromJson(Map<String, dynamic> json) {
    return DueReminder(
      id: json['id']?.toString() ?? '',
      userId: json['user_id']?.toString() ?? '',
      taskId: json['task_id']?.toString() ?? '',
      option: json['option']?.toString() ?? '10 Minutes',
      remindAt: json['remind_at']?.toString(),
      dismissed: json['dismissed'] == true,
      taskTitle: json['task_title']?.toString(),
      taskDueDate: json['task_due_date']?.toString(),
    );
  }
}