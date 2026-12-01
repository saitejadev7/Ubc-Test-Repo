import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_helpers.dart';
import '../../../../core/widgets/offline_banner.dart';
import '../../../../core/widgets/shimmer_skeleton.dart';
import '../controllers/productivity_controller.dart';
import '../controllers/goals_controller.dart';
import '../widgets/productivity_responsive_shell.dart';
import '../widgets/wellbeing_banner_widget.dart';
import '../widgets/reminder_toasts_widget.dart';
import '../widgets/timeline/today_timeline_widget.dart';
import '../widgets/projects/project_list_widget.dart';
import '../widgets/insights/productivity_stats_bar.dart';
import '../widgets/insights/productivity_trend_chart.dart';
import '../widgets/insights/task_category_chart.dart';
import '../widgets/insights/productivity_insights_panel.dart';
import '../widgets/goals/productivity_goals_tab.dart';
import '../widgets/chat/elly_productivity_chat_widget.dart';
import '../widgets/modals/task_form_modal.dart';
import '../widgets/modals/project_form_modal.dart';

class ProductivityPageScreen extends StatefulWidget {
  final VoidCallback? onGoBack;

  const ProductivityPageScreen({super.key, this.onGoBack});

  @override
  State<ProductivityPageScreen> createState() => _ProductivityPageScreenState();
}

class _ProductivityPageScreenState extends State<ProductivityPageScreen> {
  String _activeTab = 'insights';

  final List<Map<String, String>> _tabs = const [
    {'key': 'today', 'label': 'Today'},
    {'key': 'projects', 'label': 'Projects & Tasks'},
    {'key': 'insights', 'label': 'Work Insights'},
    {'key': 'goals', 'label': 'Productivity Goals'},
  ];

  Widget _buildTabBody(ProductivityController controller, GoalsController goalsController) {
    if (_activeTab == 'today') {
      return TodayTimelineWidget(
        controller: controller,
        onNewTask: () {
          TaskFormModal.show(
            context,
            projects: controller.projects,
            defaultDate: DateHelpers.toDateInputValue(controller.selectedDate),
            onSubmit: ({
              required String title,
              required String projectId,
              String? description,
              required String category,
              String? dueDate,
              String recurrence = 'None',
              String? reminderOption,
              String? status,
            }) {
              return controller.createTask(
                title: title,
                projectId: projectId,
                description: description,
                category: category,
                dueDate: dueDate,
                recurrence: recurrence,
                reminderOption: reminderOption,
              );
            },
          );
        },
        onEditTask: (task) {
          TaskFormModal.show(
            context,
            task: task,
            projects: controller.projects,
            onSubmit: ({
              required String title,
              required String projectId,
              String? description,
              required String category,
              String? dueDate,
              String recurrence = 'None',
              String? reminderOption,
              String? status,
            }) {
              return controller.updateTask(
                task.id,
                title: title,
                description: description,
                category: category,
                dueDate: dueDate,
                status: status,
                reminderOption: reminderOption,
              );
            },
          );
        },
      );
    } else if (_activeTab == 'projects') {
      return ProjectListWidget(
        controller: controller,
        onNewProject: () => ProjectFormModal.show(
          context,
          onSubmit: ({required String name, String? description, String? dueDate}) {
            return controller.createProject(name: name, description: description, dueDate: dueDate);
          },
        ),
        onEditProject: (project) => ProjectFormModal.show(
          context,
          project: project,
          onSubmit: ({required String name, String? description, String? dueDate}) {
            return controller.updateProject(project.id, name: name, description: description, dueDate: dueDate);
          },
        ),
        onNewTaskForProject: (projectId) {
          TaskFormModal.show(
            context,
            projects: controller.projects,
            defaultProjectId: projectId,
            onSubmit: ({
              required String title,
              required String projectId,
              String? description,
              required String category,
              String? dueDate,
              String recurrence = 'None',
              String? reminderOption,
              String? status,
            }) {
              return controller.createTask(
                title: title,
                projectId: projectId,
                description: description,
                category: category,
                dueDate: dueDate,
                recurrence: recurrence,
                reminderOption: reminderOption,
              );
            },
          );
        },
        onEditTask: (task) {
          TaskFormModal.show(
            context,
            task: task,
            projects: controller.projects,
            onSubmit: ({
              required String title,
              required String projectId,
              String? description,
              required String category,
              String? dueDate,
              String recurrence = 'None',
              String? reminderOption,
              String? status,
            }) {
              return controller.updateTask(
                task.id,
                title: title,
                description: description,
                category: category,
                dueDate: dueDate,
                status: status,
                reminderOption: reminderOption,
              );
            },
          );
        },
      );
    } else if (_activeTab == 'insights') {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (controller.stats != null) ProductivityStatsBar(stats: controller.stats!),
          const SizedBox(height: 12),
          ProductivityInsightsPanel(
            insight: controller.insight,
            isLoading: controller.isInsightLoading,
            error: controller.insightError,
            onRefresh: controller.loadInsights,
          ),
          const SizedBox(height: 12),
          if (controller.stats != null) ...[
            ProductivityTrendChart(stats: controller.stats!),
            const SizedBox(height: 12),
            TaskCategoryChart(stats: controller.stats!),
          ],
        ],
      );
    } else {
      return ProductivityGoalsTab(
        productivityController: controller,
        goalsController: goalsController,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<ProductivityController>();
    final goalsController = context.watch<GoalsController>();

    return ProductivityResponsiveShell(
      header: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.border, width: 1.0)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GestureDetector(
                  onTap: widget.onGoBack ?? () => Navigator.of(context).maybePop(),
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    margin: const EdgeInsets.only(right: 6),
                    decoration: BoxDecoration(
                      color: AppColors.cardFill,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.border, width: 1),
                    ),
                    child: const Icon(LucideIcons.chevronLeft, color: AppColors.primary, size: 16),
                  ),
                ),
                const Icon(LucideIcons.listTodo, color: AppColors.primary, size: 18),
                const SizedBox(width: 8),
                const Flexible(
                  fit: FlexFit.loose,
                  child: Text(
                    'Productivity & Work Intelligence',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textWhite,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2E224E),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    'FEATURE 6',
                    style: TextStyle(
                      fontSize: 8.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                      letterSpacing: 0.6,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 3),
            const Text(
              'Plan your day · Track projects and tasks · Understand how you work',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 10.5, color: AppColors.textMuted),
            ),
          ],
        ),
      ),
      body: Stack(
        children: [
          // ScrollConfiguration hides the browser scrollbar completely
          ScrollConfiguration(
            behavior: const ScrollBehavior().copyWith(scrollbars: false),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (controller.errorMessage != null)
                    OfflineBanner(
                      message: controller.errorMessage!,
                      isRetrying: controller.isLoading,
                      onRetry: controller.loadAll,
                    ),

                  if (controller.wellbeingMessage != null)
                    WellbeingBannerWidget(
                      message: controller.wellbeingMessage!,
                      onDismiss: controller.dismissWellbeing,
                    ),

                  Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    decoration: const BoxDecoration(
                      border: Border(bottom: BorderSide(color: AppColors.border, width: 1.0)),
                    ),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minWidth: 410),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: _tabs.map((tab) {
                            final isActive = _activeTab == tab['key'];
                            return InkWell(
                              onTap: () {
                                setState(() => _activeTab = tab['key']!);
                                if (tab['key'] == 'insights' && controller.insight == null) {
                                  controller.loadInsights();
                                }
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                decoration: BoxDecoration(
                                  border: Border(
                                    bottom: BorderSide(
                                      color: isActive ? AppColors.primary : Colors.transparent,
                                      width: 2.0,
                                    ),
                                  ),
                                ),
                                child: Text(
                                  tab['label']!,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: isActive ? AppColors.textWhite : AppColors.textMuted,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  ),

                  if (controller.isLoading && controller.tasks.isEmpty)
                    const Column(
                      children: [
                        ShimmerSkeletonCard(height: 50),
                        SizedBox(height: 12),
                        ShimmerSkeletonCard(height: 120),
                      ],
                    )
                  else
                    _buildTabBody(controller, goalsController),
                ],
              ),
            ),
          ),

          ReminderToastsWidget(
            reminders: controller.activeReminders,
            onDismiss: controller.dismissReminder,
          ),
        ],
      ),
      chatWidget: EllyProductivityChatWidget(
        controller: controller,
        goalsController: goalsController,
      ),
    );
  }
}