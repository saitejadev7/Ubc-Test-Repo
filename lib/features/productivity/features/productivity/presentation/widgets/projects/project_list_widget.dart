import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/utils/date_helpers.dart';
import '../../../../../core/widgets/thin_progress_bar.dart';
import '../../../data/models/productivity_project.dart';
import '../../../data/models/productivity_task.dart';
import '../../controllers/productivity_controller.dart';

class ProjectListWidget extends StatefulWidget {
  final ProductivityController controller;
  final VoidCallback onNewProject;
  final ValueChanged<ProductivityProject> onEditProject;
  final ValueChanged<String> onNewTaskForProject;
  final ValueChanged<ProductivityTask> onEditTask;

  const ProjectListWidget({
    super.key,
    required this.controller,
    required this.onNewProject,
    required this.onEditProject,
    required this.onNewTaskForProject,
    required this.onEditTask,
  });

  @override
  State<ProjectListWidget> createState() => _ProjectListWidgetState();
}

class _ProjectListWidgetState extends State<ProjectListWidget> {
  final Set<String> _expandedProjectIds = {};

  void _toggleExpand(String id) {
    setState(() {
      if (_expandedProjectIds.contains(id)) {
        _expandedProjectIds.remove(id);
      } else {
        _expandedProjectIds.add(id);
      }
    });
  }

  void _confirmDeleteProject(BuildContext context, ProductivityProject project, int taskCount) {
    final warning = taskCount > 0
        ? 'Delete "${project.name}" and its $taskCount task${taskCount == 1 ? "" : "s"}? This cannot be undone.'
        : 'Delete "${project.name}"?';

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
            title: const Text('Delete Project', style: TextStyle(color: AppColors.primary, fontSize: 15)),
        content: Text(warning, style: const TextStyle(fontSize: 13, color: AppColors.textPrimary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textMuted)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              widget.controller.deleteProject(project.id);
            },
            child: const Text('Delete', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    ),
  ),
);
  }

  @override
  Widget build(BuildContext context) {
    final projects = widget.controller.projects;
    final tasksByProject = widget.controller.tasksByProject;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Action Bar (+ New Project button & total counter)
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            ElevatedButton.icon(
              onPressed: widget.onNewProject,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.buttonBg,
                foregroundColor: AppColors.buttonText,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              icon: const Icon(LucideIcons.plus, size: 15, color: AppColors.buttonText),
              label: const Text(
                'New Project',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.buttonText),
              ),
            ),
            Text(
              '${projects.length} project${projects.length == 1 ? "" : "s"} · ${widget.controller.tasks.length} task${widget.controller.tasks.length == 1 ? "" : "s"}',
              style: const TextStyle(fontSize: 12.5, color: AppColors.textMuted),
            ),
          ],
        ),
        const SizedBox(height: 18),

        // Projects List / Empty State
        if (projects.isEmpty)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 20),
            decoration: BoxDecoration(
              color: AppColors.cardFill.withOpacity(0.3),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border, width: 1.2),
            ),
            child: const Column(
              children: [
                Icon(LucideIcons.folderOpen, size: 28, color: AppColors.textSubtle),
                SizedBox(height: 10),
                Text(
                  'No projects yet — create one to start adding tasks.',
                  style: TextStyle(fontSize: 13, color: AppColors.textSubtle),
                ),
              ],
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: projects.length,
            separatorBuilder: (_, __) => const SizedBox(height: 16),
            itemBuilder: (context, i) {
              final project = projects[i];
              final pTasks = tasksByProject[project.id] ?? [];
              final done = pTasks.where((t) => t.status == 'Done').length;
              final pct = pTasks.isNotEmpty ? ((done / pTasks.length) * 100).round() : 0;
              final isExpanded = _expandedProjectIds.contains(project.id);

              final Color barColor = pct == 100
                  ? AppColors.success
                  : pct >= 50
                      ? AppColors.primary
                      : AppColors.warning;

              return ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF281C48),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFF453570), width: 1.2),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Top colored accent bar
                      Container(
                        height: 3,
                        color: barColor,
                      ),

                      // Card Content
                      Padding(
                        padding: const EdgeInsets.all(18.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                InkWell(
                                  onTap: () => _toggleExpand(project.id),
                                  borderRadius: BorderRadius.circular(4),
                                  child: Padding(
                                    padding: const EdgeInsets.only(right: 8.0),
                                    child: Icon(
                                      isExpanded ? LucideIcons.chevronDown : LucideIcons.chevronRight,
                                      size: 16,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    project.name,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(LucideIcons.plus, size: 16),
                                      color: AppColors.primary,
                                      visualDensity: VisualDensity.compact,
                                      onPressed: () => widget.onNewTaskForProject(project.id),
                                    ),
                                    IconButton(
                                      icon: const Icon(LucideIcons.pencil, size: 14),
                                      color: AppColors.textMuted,
                                      visualDensity: VisualDensity.compact,
                                      onPressed: () => widget.onEditProject(project),
                                    ),
                                    IconButton(
                                      icon: const Icon(LucideIcons.trash2, size: 14),
                                      color: AppColors.textMuted,
                                      visualDensity: VisualDensity.compact,
                                      onPressed: () => _confirmDeleteProject(context, project, pTasks.length),
                                    ),
                                  ],
                                ),
                              ],
                            ),

                            if (project.description != null && project.description!.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Padding(
                                padding: const EdgeInsets.only(left: 24.0),
                                child: Text(
                                  project.description!,
                                  style: const TextStyle(fontSize: 12.5, color: Color(0xFFB5A7D8)),
                                ),
                              ),
                            ],

                            const SizedBox(height: 16),

                            ThinProgressBar(percentage: pct.toDouble(), barColor: barColor),
                            const SizedBox(height: 8),

                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '$pct% complete',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                                Text(
                                  '$done of ${pTasks.length} tasks done',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFFB5A7D8),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      if (isExpanded)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                          decoration: const BoxDecoration(
                            border: Border(top: BorderSide(color: Color(0xFF453570), width: 1.0)),
                          ),
                          child: pTasks.isEmpty
                              ? const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 8.0),
                                  child: Text('No tasks in this project yet.', style: TextStyle(fontSize: 12, color: AppColors.textSubtle)),
                                )
                              : ListView.separated(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: pTasks.length,
                                  separatorBuilder: (_, __) => const Divider(color: Color(0xFF453570), height: 14),
                                  itemBuilder: (context, idx) {
                                    final task = pTasks[idx];
                                    final isDone = task.status == 'Done';
                                    final due = DateHelpers.parseApiDate(task.dueDate);

                                    return InkWell(
                                      onTap: () => widget.onEditTask(task),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(vertical: 4.0),
                                        child: Row(
                                          children: [
                                            InkWell(
                                              onTap: () => widget.controller.cycleTaskStatus(task),
                                              borderRadius: BorderRadius.circular(5),
                                              child: Container(
                                                width: 18,
                                                height: 18,
                                                decoration: BoxDecoration(
                                                  borderRadius: BorderRadius.circular(5),
                                                  border: Border.all(
                                                    color: isDone ? AppColors.success : AppColors.border,
                                                    width: 1.5,
                                                  ),
                                                  color: isDone ? AppColors.success : Colors.transparent,
                                                ),
                                                child: isDone
                                                    ? const Center(child: Text('✓', style: TextStyle(fontSize: 11, color: Colors.white, fontWeight: FontWeight.bold)))
                                                    : null,
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Text(
                                              task.title,
                                              style: TextStyle(
                                                fontSize: 13,
                                                color: isDone ? AppColors.textSubtle : Colors.white,
                                                decoration: isDone ? TextDecoration.lineThrough : null,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Text(task.category, style: const TextStyle(fontSize: 11, color: AppColors.textSubtle)),
                                          const SizedBox(width: 12),
                                          Text(
                                            due != null ? DateFormat('d MMM').format(due) : '—',
                                            style: const TextStyle(fontSize: 11, color: AppColors.textSubtle),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}