import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/utils/date_helpers.dart';
import '../../../data/models/productivity_task.dart';
import '../../controllers/productivity_controller.dart';
import 'task_row_item.dart';

class TodayTimelineWidget extends StatelessWidget {
  final ProductivityController controller;
  final VoidCallback onNewTask;
  final ValueChanged<ProductivityTask> onEditTask;

  const TodayTimelineWidget({
    super.key,
    required this.controller,
    required this.onNewTask,
    required this.onEditTask,
  });

  void _confirmDeleteTask(BuildContext context, ProductivityTask task) {
    final inSeries = task.recurrenceGroupId != null && task.recurrenceGroupId!.isNotEmpty;

    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.65),
      builder: (ctx) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: AlertDialog(
            backgroundColor: AppColors.deepSurface,
            insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: Text(inSeries ? 'Delete Recurring Task' : 'Delete Task', style: const TextStyle(color: AppColors.primary, fontSize: 15)),
        content: Text(
          inSeries ? 'Delete all recurring occurrences of "${task.title}", or just this one?' : 'Delete "${task.title}"?',
          style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textMuted)),
          ),
          if (inSeries)
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                controller.deleteTask(task.id, series: false);
              },
              child: const Text('Just this one', style: TextStyle(color: AppColors.primary)),
            ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              controller.deleteTask(task.id, series: inSeries);
            },
            child: Text(inSeries ? 'All occurrences' : 'Delete', style: const TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    ),
  ),
);
  }

  @override
  Widget build(BuildContext context) {
    final selectedDate = controller.selectedDate;
    final isToday = DateHelpers.isSameDay(selectedDate, DateTime.now());
    final dayTasks = controller.tasksForSelectedDate;
    final undated = controller.undatedBacklog;
    final projectMap = {for (var p in controller.projects) p.id: p.name};

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Responsive Date Switcher Header (fixes the 77px overflow)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.cardFill.withOpacity(0.55),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border, width: 1.2),
          ),
          child: Row(
            children: [
              // Left Chevron Box
              InkWell(
                onTap: () => controller.shiftDate(-1),
                borderRadius: BorderRadius.circular(6),
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: const Color(0xFF16112C),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Center(
                    child: Icon(LucideIcons.chevronLeft, size: 15, color: AppColors.textPrimary),
                  ),
                ),
              ),
              const SizedBox(width: 8),

              // Date Text & Status (auto-scales with Flexible)
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            DateFormat('E, d MMM').format(selectedDate),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textWhite,
                            ),
                          ),
                        ),
                        if (isToday) ...[
                          const SizedBox(width: 5),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                            decoration: BoxDecoration(
                              color: const Color(0xFF2B2349),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              'TODAY',
                              style: TextStyle(
                                fontSize: 8,
                                fontWeight: FontWeight.w800,
                                color: AppColors.primary,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      dayTasks.isEmpty
                          ? 'Nothing scheduled'
                          : '${dayTasks.where((t) => t.status == "Done").length} of ${dayTasks.length} done',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 10.5, color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),

              // Right Chevron Box
              InkWell(
                onTap: () => controller.shiftDate(1),
                borderRadius: BorderRadius.circular(6),
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: const Color(0xFF16112C),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Center(
                    child: Icon(LucideIcons.chevronRight, size: 15, color: AppColors.textPrimary),
                  ),
                ),
              ),
              const SizedBox(width: 8),

              // + Task Button (Solid Lavender Pill)
              ElevatedButton.icon(
                onPressed: onNewTask,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.buttonBg,
                  foregroundColor: AppColors.buttonText,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  minimumSize: const Size(0, 32),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)),
                ),
                icon: const Icon(LucideIcons.plus, size: 13, color: AppColors.buttonText),
                label: const Text(
                  'Task',
                  style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppColors.buttonText),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // Empty State or Tasks List
        if (dayTasks.isEmpty)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 20),
            decoration: BoxDecoration(
              color: AppColors.cardFill.withOpacity(0.2),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border, width: 1.2),
            ),
            child: const Row(
              children: [
                Icon(LucideIcons.calendar, size: 22, color: AppColors.textSubtle),
                Expanded(
                  child: Center(
                    child: Text(
                      'No tasks due on this day.',
                      style: TextStyle(fontSize: 13, color: AppColors.textMuted),
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: dayTasks.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final task = dayTasks[i];
              return TaskRowItem(
                task: task,
                projectName: projectMap[task.projectId] ?? '—',
                isBusy: controller.busyTaskId == task.id,
                onCycle: () => controller.cycleTaskStatus(task),
                onEdit: () => onEditTask(task),
                onDelete: () => _confirmDeleteTask(context, task),
              );
            },
          ),

        if (undated.isNotEmpty) ...[
          const SizedBox(height: 22),
          Text(
            'NO DUE DATE (${undated.length})',
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
              color: AppColors.textSubtle,
            ),
          ),
          const SizedBox(height: 10),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: undated.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final task = undated[i];
              return TaskRowItem(
                task: task,
                projectName: projectMap[task.projectId] ?? '—',
                isBusy: controller.busyTaskId == task.id,
                onCycle: () => controller.cycleTaskStatus(task),
                onEdit: () => onEditTask(task),
                onDelete: () => _confirmDeleteTask(context, task),
              );
            },
          ),
        ],
      ],
    );
  }
}