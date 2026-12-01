import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/widgets/glass_card.dart';
import '../../../../../core/widgets/thin_progress_bar.dart';
import '../../../data/models/productivity_goal.dart';
import '../../../data/models/productivity_project.dart';
import '../../../data/models/productivity_stats.dart';
import '../../../data/models/productivity_task.dart';
import '../../controllers/goals_controller.dart';

class GoalCardWidget extends StatelessWidget {
  final ProductivityGoal goal;
  final ProductivityStats? stats;
  final List<ProductivityTask> tasks;
  final List<ProductivityProject> projects;
  final GoalsController controller;
  final VoidCallback onEdit;

  const GoalCardWidget({
    super.key,
    required this.goal,
    required this.stats,
    required this.tasks,
    required this.projects,
    required this.controller,
    required this.onEdit,
  });

  void _promptManualProgress(BuildContext context) {
    final unit = GoalsController.targetUnits[goal.type] ?? '';
    final textController = TextEditingController();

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
            title: Text('Log progress: ${goal.title}', style: const TextStyle(color: AppColors.primary, fontSize: 14)),
        content: TextField(
          controller: textController,
          autofocus: true,
          keyboardType: TextInputType.number,
          style: const TextStyle(color: Colors.white, fontSize: 14),
          decoration: InputDecoration(
            hintText: 'Amount in $unit',
            hintStyle: const TextStyle(color: AppColors.textSubtle),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel', style: TextStyle(color: AppColors.textMuted))),
          TextButton(
            onPressed: () {
              final val = double.tryParse(textController.text.trim());
              if (val != null && val > 0) {
                controller.logManualContribution(goal.id, val);
              }
              Navigator.pop(ctx);
            },
            child: const Text('Add', style: TextStyle(color: AppColors.primary)),
          ),
        ],
      ),
    ),
  ),
);
  }

  @override
  Widget build(BuildContext context) {
    final current = controller.computeProgress(goal, stats, tasks);
    final pct = controller.computePercentage(goal, stats, tasks);
    final unit = GoalsController.targetUnits[goal.type] ?? '';
    final typeLabel = GoalsController.typeLabels[goal.type] ?? goal.type;

    final Color barColor = pct >= 80
        ? AppColors.success
        : pct >= 40
            ? AppColors.primary
            : AppColors.warning;

    final usesCadence = goal.type == 'tasks_completed' || goal.type == 'category_focus';
    final scopeLabel = goal.type == 'category_focus'
        ? (goal.category ?? 'General')
        : goal.type == 'project_completion'
            ? (projects.firstWhere((p) => p.id == goal.projectId, orElse: () => const ProductivityProject(id: '', userId: '', name: 'project')).name)
            : usesCadence
                ? (goal.cadence == 'daily' ? 'per day' : 'per week')
                : 'overall';

    return GlassCard(
      borderTopColor: barColor,
      borderTopWidth: 3.0,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      goal.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textWhite),
                    ),
                    const SizedBox(height: 3),
                    Wrap(
                      spacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          typeLabel.toUpperCase(),
                          style: const TextStyle(fontSize: 9.5, color: AppColors.textMuted, fontWeight: FontWeight.w700, letterSpacing: 0.5),
                        ),
                        Text('· $scopeLabel', style: const TextStyle(fontSize: 10, color: AppColors.textMuted)),
                        if (goal.deadline.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                            decoration: BoxDecoration(
                              color: AppColors.border,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(goal.deadline, style: const TextStyle(fontSize: 9, color: AppColors.textMuted)),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  TextButton(
                    onPressed: () => _promptManualProgress(context),
                    style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(40, 26)),
                    child: const Text('+ Log', style: TextStyle(fontSize: 11, color: AppColors.primary)),
                  ),
                  TextButton(
                    onPressed: onEdit,
                    style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(36, 26)),
                    child: const Text('Edit', style: TextStyle(fontSize: 11, color: AppColors.primary)),
                  ),
                  TextButton(
                    onPressed: () => controller.deleteGoal(goal.id),
                    style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(42, 26)),
                    child: const Text('Delete', style: TextStyle(fontSize: 11, color: AppColors.error)),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),

          ThinProgressBar(percentage: pct.toDouble(), barColor: barColor),
          const SizedBox(height: 6),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$pct% ${usesCadence ? "this period" : "complete"}',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: barColor),
              ),
              Text(
                '${current.round()} · ${goal.targetValue.toInt()} $unit',
                style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
              ),
            ],
          ),
        ],
      ),
    );
  }
}