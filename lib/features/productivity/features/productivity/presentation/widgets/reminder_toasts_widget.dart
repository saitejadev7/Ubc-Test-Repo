import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_helpers.dart';
import '../../data/models/due_reminder.dart';

class ReminderToastsWidget extends StatelessWidget {
  final List<DueReminder> reminders;
  final ValueChanged<DueReminder> onDismiss;

  const ReminderToastsWidget({
    super.key,
    required this.reminders,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    if (reminders.isEmpty) return const SizedBox.shrink();

    return Positioned(
      bottom: 24,
      right: 24,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 320),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: reminders.map<Widget>((r) {
            final due = DateHelpers.parseApiDate(r.taskDueDate);

            return Container(
              margin: const EdgeInsets.only(top: 8),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.deepSurface,
                borderRadius: BorderRadius.circular(11),
                border: const Border(
                  top: BorderSide(color: AppColors.border, width: 1.5),
                  right: BorderSide(color: AppColors.border, width: 1.5),
                  bottom: BorderSide(color: AppColors.border, width: 1.5),
                  left: BorderSide(color: AppColors.warning, width: 4.0),
                ),
                boxShadow: const [
                  BoxShadow(color: Colors.black45, blurRadius: 18, offset: Offset(0, 6)),
                ],
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      color: AppColors.warning.withOpacity(0.18),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(LucideIcons.bell, size: 13, color: AppColors.warning),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          r.taskTitle ?? 'Task reminder',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Due ${due != null ? DateFormat('E HH:mm').format(due) : "soon"} · ${r.option} warning',
                          style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(LucideIcons.x, size: 14, color: AppColors.textSubtle),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () => onDismiss(r),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}