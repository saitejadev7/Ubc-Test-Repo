import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/widgets/glass_card.dart';
import '../../../../../core/widgets/custom_text_input.dart';
import '../../../../../core/widgets/custom_date_time_input.dart';
import '../../../data/models/productivity_goal.dart';
import '../../controllers/goals_controller.dart';
import '../../controllers/productivity_controller.dart';
import 'goal_card_widget.dart';

class ProductivityGoalsTab extends StatefulWidget {
  final ProductivityController productivityController;
  final GoalsController goalsController;

  const ProductivityGoalsTab({
    super.key,
    required this.productivityController,
    required this.goalsController,
  });

  @override
  State<ProductivityGoalsTab> createState() => _ProductivityGoalsTabState();
}

class _ProductivityGoalsTabState extends State<ProductivityGoalsTab> {
  void _showAddGoalDialog() {
    String type = 'tasks_completed';
    String title = '';
    String target = '20';
    String cadence = 'weekly';
    String category = 'Work';
    String projectId = widget.productivityController.projects.isNotEmpty
        ? widget.productivityController.projects.first.id
        : '';
    DateTime deadline = DateTime.now().add(const Duration(days: 7));

    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.65),
      builder: (ctx) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 370),
          child: StatefulBuilder(
            builder: (context, setDialogState) {
              final usesCadence = type == 'tasks_completed' || type == 'category_focus';

              return AlertDialog(
                backgroundColor: AppColors.deepSurface,
                insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                title: const Text('New Productivity Goal', style: TextStyle(color: AppColors.primary, fontSize: 14)),
                content: SizedBox(
                  width: double.maxFinite,
                  child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CustomTextInput(
                      label: 'Goal title',
                      placeholder: 'e.g. Ship 20 tasks a week',
                      value: title,
                      onChanged: (v) => title = v,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: type,
                      decoration: const InputDecoration(labelText: 'Goal type'),
                      dropdownColor: AppColors.deepSurface,
                      items: GoalsController.typeLabels.entries
                          .map((e) => DropdownMenuItem(value: e.key, child: Text(e.value)))
                          .toList(),
                      onChanged: (v) => setDialogState(() => type = v ?? 'tasks_completed'),
                    ),
                    const SizedBox(height: 12),
                    CustomTextInput(
                      label: 'Target',
                      placeholder: '20',
                      value: target,
                      isNumeric: true,
                      onChanged: (v) => target = v,
                    ),
                    const SizedBox(height: 12),
                    if (usesCadence)
                      DropdownButtonFormField<String>(
                        value: cadence,
                        decoration: const InputDecoration(labelText: 'Cadence'),
                        dropdownColor: AppColors.deepSurface,
                        items: const [
                          DropdownMenuItem(value: 'daily', child: Text('Daily')),
                          DropdownMenuItem(value: 'weekly', child: Text('Weekly')),
                        ],
                        onChanged: (v) => setDialogState(() => cadence = v ?? 'weekly'),
                      ),
                    const SizedBox(height: 12),
                    CustomDateInput(
                      label: 'Deadline',
                      selectedDate: deadline,
                      onDateSelected: (d) => setDialogState(() => deadline = d),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel', style: TextStyle(color: AppColors.textMuted))),
              ElevatedButton(
                onPressed: () {
                  final targetVal = double.tryParse(target) ?? 10.0;
                  widget.goalsController.addGoal(
                    ProductivityGoal(
                      id: DateTime.now().millisecondsSinceEpoch.toString(),
                      title: title.trim().isEmpty ? 'Productivity Target' : title.trim(),
                      type: type,
                      targetValue: targetVal,
                      cadence: usesCadence ? cadence : null,
                      category: type == 'category_focus' ? category : null,
                      projectId: type == 'project_completion' ? projectId : null,
                      deadline: '${deadline.year}-${deadline.month.toString().padLeft(2, '0')}-${deadline.day.toString().padLeft(2, '0')}',
                      createdAt: DateTime.now().toIso8601String(),
                    ),
                  );
                  Navigator.pop(ctx);
                },
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: AppColors.deepSurface),
                child: const Text('Add Goal'),
              ),
            ],
          );
        },
      ),
    ),
  ),
);
  }

  @override
  Widget build(BuildContext context) {
    final gc = widget.goalsController;
    final pc = widget.productivityController;
    final goals = gc.goals;
    final suggestions = gc.suggestions;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Responsive Header (Mobile vs Desktop)
        LayoutBuilder(
          builder: (context, constraints) {
            final isNarrow = constraints.maxWidth < 460;

            if (isNarrow) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Productivity Goals',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        goals.isEmpty ? 'No goals yet — add one below.' : '${goals.length} active goal${goals.length == 1 ? "" : "s"}',
                        style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: gc.isSuggesting ? null : () => gc.loadSuggestions(),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: AppColors.border),
                            foregroundColor: AppColors.primary,
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          child: Text(
                            gc.isSuggesting ? 'Reading…' : 'Suggest goals',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _showAddGoalDialog,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: AppColors.deepSurface,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          child: const Text(
                            '+ Add Goal',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              );
            }

            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Productivity Goals',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        goals.isEmpty ? 'No goals yet — add one below.' : '${goals.length} active goal${goals.length == 1 ? "" : "s"}',
                        style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    OutlinedButton(
                      onPressed: gc.isSuggesting ? null : () => gc.loadSuggestions(),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.border),
                        foregroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      child: Text(
                        gc.isSuggesting ? 'Reading activity…' : 'Suggest goals',
                        style: const TextStyle(fontSize: 12.5),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: _showAddGoalDialog,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.deepSurface,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      child: const Text(
                        '+ Add Goal',
                        style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 16),

        // AI Suggestions Card
        if (suggestions != null && suggestions.isNotEmpty)
          GlassCard(
            borderLeftColor: AppColors.primary,
            borderLeftWidth: 3.0,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Suggested from your activity', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 13)),
                    TextButton(onPressed: gc.dismissSuggestions, child: const Text('Dismiss', style: TextStyle(color: AppColors.textSubtle, fontSize: 11))),
                  ],
                ),
                ...suggestions.map((s) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6.0),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(s.title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5, color: Colors.white)),
                                Text(s.rationale, style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
                              ],
                            ),
                          ),
                          ElevatedButton(
                            onPressed: () => gc.acceptSuggestion(s),
                            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: AppColors.deepSurface, padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4)),
                            child: const Text('Add', style: TextStyle(fontSize: 11)),
                          ),
                        ],
                      ),
                    )),
              ],
            ),
          ),

        if (goals.isEmpty)
          Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.04),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
            ),
            child: const Row(
              children: [
                Text('🎯', style: TextStyle(fontSize: 24)),
                SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Set a productivity goal to get started', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 13)),
                      SizedBox(height: 2),
                      Text('Track throughput, build a streak, or push a project over the line.', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
                    ],
                  ),
                ),
              ],
            ),
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 420,
              mainAxisExtent: 122, // Increased from 110 to give the progress bar and labels extra clearance
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: goals.length,
            itemBuilder: (context, i) {
              return GoalCardWidget(
                goal: goals[i],
                stats: pc.stats,
                tasks: pc.tasks,
                projects: pc.projects,
                controller: gc,
                onEdit: _showAddGoalDialog,
              );
            },
          ),
      ],
    );
  }
}