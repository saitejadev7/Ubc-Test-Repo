// import 'package:flutter/material.dart';
// import 'package:lucide_icons_flutter/lucide_icons.dart';
// import '../../../../../core/theme/app_colors.dart';
// import '../../../../../core/widgets/glass_card.dart';
// import '../../../data/models/productivity_stats.dart';

// class ProductivityStatsBar extends StatelessWidget {
//   final ProductivityStats stats;

//   const ProductivityStatsBar({super.key, required this.stats});

//   String _formatHours(double hours) {
//     if (hours <= 0) return '—';
//     if (hours < 1) return '${(hours * 60).round()}m';
//     if (hours < 24) return '${hours.toStringAsFixed(1)}h';
//     return '${(hours / 24).toStringAsFixed(1)}d';
//   }

//   @override
//   Widget build(BuildContext context) {
//     final thisWeek = stats.tasksCompletedThisWeek;
//     final lastWeek = stats.tasksCompletedPreviousWeek;
//     final delta = thisWeek - lastWeek;

//     final String deltaLabel;
//     if (lastWeek == 0 && thisWeek == 0) {
//       deltaLabel = 'No activity yet';
//     } else if (delta > 0) {
//       deltaLabel = '$delta more than last week';
//     } else if (delta < 0) {
//       deltaLabel = '${delta.abs()} fewer than last week';
//     } else {
//       deltaLabel = 'Same as last week';
//     }

//     final overduePct = (stats.overdueRate * 100).round();
//     final Color overdueColor = overduePct == 0
//         ? AppColors.success
//         : overduePct <= 20
//             ? AppColors.warning
//             : AppColors.error;

//     return LayoutBuilder(
//       builder: (context, constraints) {
//         final isCompact = constraints.maxWidth < 650;
//         final width = isCompact ? (constraints.maxWidth - 10) / 2 : (constraints.maxWidth - 30) / 4;

//         return Wrap(
//           spacing: 10,
//           runSpacing: 10,
//           children: [
//             SizedBox(
//               width: width,
//               child: _StatChip(
//                 label: 'Completed',
//                 value: '$thisWeek',
//                 subtext: deltaLabel,
//                 color: delta >= 0 ? AppColors.success : AppColors.warning,
//                 icon: const Icon(LucideIcons.circleCheck, size: 12),
//               ),
//             ),
//             SizedBox(
//               width: width,
//               child: _StatChip(
//                 label: 'Streak',
//                 value: '${stats.streakDays}d',
//                 subtext: stats.streakDays > 0 ? 'Consecutive active days' : 'Complete a task to start',
//                 color: AppColors.primary,
//                 icon: const Icon(LucideIcons.flame, size: 12),
//               ),
//             ),
//             SizedBox(
//               width: width,
//               child: _StatChip(
//                 label: 'Avg Completion',
//                 value: _formatHours(stats.avgCompletionTimeHours),
//                 subtext: 'Creation to done',
//                 color: AppColors.primary,
//                 icon: const Icon(LucideIcons.clock, size: 12),
//               ),
//             ),
//             SizedBox(
//               width: width,
//               child: _StatChip(
//                 label: 'Overdue Rate',
//                 value: '$overduePct%',
//                 subtext: 'Share late or overdue',
//                 color: overdueColor,
//                 icon: const Icon(LucideIcons.triangleAlert, size: 12),
//               ),
//             ),
//           ],
//         );
//       },
//     );
//   }
// }

// class _StatChip extends StatelessWidget {
//   final String label;
//   final String value;
//   final String subtext;
//   final Color color;
//   final Widget icon;

//   const _StatChip({
//     required this.label,
//     required this.value,
//     required this.subtext,
//     required this.color,
//     required this.icon,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return GlassCard(
//       borderTopColor: color,
//       borderTopWidth: 3.0,
//       padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               IconTheme(data: IconThemeData(color: color, size: 12), child: icon),
//               const SizedBox(width: 5),
//               Text(
//                 label.toUpperCase(),
//                 style: const TextStyle(
//                   fontSize: 10,
//                   fontWeight: FontWeight.w700,
//                   color: AppColors.textMuted,
//                   letterSpacing: 0.5,
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 6),
//           Text(
//             value,
//             style: TextStyle(
//               fontSize: 22,
//               fontWeight: FontWeight.w800,
//               color: color,
//               height: 1.1,
//             ),
//           ),
//           const SizedBox(height: 4),
//           Text(
//             subtext,
//             maxLines: 1,
//             overflow: TextOverflow.ellipsis,
//             style: const TextStyle(fontSize: 10.5, color: AppColors.textMuted),
//           ),
//         ],
//       ),
//     );
//   }
// }



// same ui on mobile screen and pc screen version
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/widgets/glass_card.dart';
import '../../../data/models/productivity_stats.dart';

class ProductivityStatsBar extends StatelessWidget {
  final ProductivityStats stats;

  const ProductivityStatsBar({super.key, required this.stats});

  String _formatHours(double hours) {
    if (hours <= 0) return '—';
    if (hours < 1) return '${(hours * 60).round()}m';
    if (hours < 24) return '${hours.toStringAsFixed(1)}h';
    return '${(hours / 24).toStringAsFixed(1)}d';
  }

  @override
  Widget build(BuildContext context) {
    final thisWeek = stats.tasksCompletedThisWeek;
    final lastWeek = stats.tasksCompletedPreviousWeek;
    final delta = thisWeek - lastWeek;

    final String deltaLabel;
    if (lastWeek == 0 && thisWeek == 0) {
      deltaLabel = '0 vs last wk';
    } else if (delta > 0) {
      deltaLabel = '+$delta vs lw';
    } else if (delta < 0) {
      deltaLabel = '-${delta.abs()} vs lw';
    } else {
      deltaLabel = 'Same';
    }

    final overduePct = (stats.overdueRate * 100).round();
    final Color overdueColor = overduePct == 0
        ? AppColors.success
        : overduePct <= 20
            ? AppColors.warning
            : AppColors.error;

    return Row(
      children: [
        Expanded(
          child: _StatChip(
            label: 'Completed',
            value: '$thisWeek',
            subtext: deltaLabel,
            color: delta >= 0 ? AppColors.success : AppColors.warning,
            icon: const Icon(LucideIcons.circleCheck, size: 13),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: _StatChip(
            label: 'Streak',
            value: '${stats.streakDays}d',
            subtext: stats.streakDays > 0 ? 'Active' : 'Start',
            color: AppColors.primary,
            icon: const Icon(LucideIcons.flame, size: 13),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: _StatChip(
            label: 'Avg Time',
            value: _formatHours(stats.avgCompletionTimeHours),
            subtext: 'To done',
            color: AppColors.primary,
            icon: const Icon(LucideIcons.clock, size: 13),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: _StatChip(
            label: 'Overdue',
            value: '$overduePct%',
            subtext: overduePct == 0 ? 'Clear' : 'Late',
            color: overdueColor,
            icon: const Icon(LucideIcons.triangleAlert, size: 13),
          ),
        ),
      ],
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final String value;
  final String subtext;
  final Color color;
  final Widget icon;

  const _StatChip({
    required this.label,
    required this.value,
    required this.subtext,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      borderTopColor: color,
      borderTopWidth: 2.0,
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: IconTheme(
              data: IconThemeData(color: color, size: 12),
              child: icon,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            value,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: color,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 8.5,
              fontWeight: FontWeight.w700,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 1),
          Text(
            subtext,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 8.0,
              color: color.withValues(alpha: 0.8),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}