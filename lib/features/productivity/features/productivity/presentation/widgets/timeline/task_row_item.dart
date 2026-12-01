import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/task_category_tokens.dart';
import '../../../../../core/utils/date_helpers.dart';
import '../../../../../core/widgets/status_pill.dart';
import '../../../data/models/productivity_task.dart';

class TaskRowItem extends StatelessWidget {
  final ProductivityTask task;
  final String projectName;
  final bool isBusy;
  final VoidCallback onCycle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const TaskRowItem({
    super.key,
    required this.task,
    required this.projectName,
    required this.isBusy,
    required this.onCycle,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final due = DateHelpers.parseApiDate(task.dueDate);
    final isDone = task.status == 'Done';
    final isOverdue = !isDone && due != null && due.isBefore(DateTime.now());

    Color statusColor;
    if (task.status == 'Done') {
      statusColor = AppColors.statusDone;
    } else if (task.status == 'Doing') {
      statusColor = AppColors.statusDoing;
    } else {
      statusColor = AppColors.statusTodo;
    }

    final catColor = TaskCategoryTokens.getColor(task.category);

    return Opacity(
      opacity: isDone ? 0.72 : 1.0,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        decoration: BoxDecoration(
          color: isDone
              ? AppColors.primary.withOpacity(0.045)
              : AppColors.primary.withOpacity(0.055),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border, width: 1.5),
        ),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 4,
                decoration: BoxDecoration(
                  color: statusColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                width: 48,
                child: Text(
                  DateHelpers.formatTime(due),
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: isOverdue ? AppColors.error : AppColors.textMuted,
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    InkWell(
                      onTap: onEdit,
                      child: Text(
                        task.title,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: isDone ? AppColors.textMuted : AppColors.textPrimary,
                          decoration: isDone ? TextDecoration.lineThrough : null,
                        ),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: catColor.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            task.category.toUpperCase(),
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              color: catColor,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                        Text(
                          projectName,
                          style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                        ),
                        if (task.recurrenceGroupId != null)
                          const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(LucideIcons.repeat, size: 10, color: AppColors.textSubtle),
                              SizedBox(width: 3),
                              Text(
                                'repeats',
                                style: TextStyle(fontSize: 10.5, color: AppColors.textSubtle),
                              ),
                            ],
                          ),
                        if (isOverdue)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.warning.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              'OVERDUE',
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.warning,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  StatusPill(
                    status: task.status,
                    isLoading: isBusy,
                    onCycle: onCycle,
                  ),
                  const SizedBox(width: 6),
                  IconButton(
                    icon: const Icon(LucideIcons.trash2, size: 14),
                    color: AppColors.textSubtle,
                    hoverColor: AppColors.error.withOpacity(0.1),
                    splashRadius: 16,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 26, minHeight: 26),
                    onPressed: isBusy ? null : onDelete,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}