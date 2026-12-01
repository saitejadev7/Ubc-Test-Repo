// import 'package:fl_chart/fl_chart.dart';
// import 'package:flutter/material.dart';
// import '../../../../../core/theme/app_colors.dart';
// import '../../../../../core/theme/task_category_tokens.dart';
// import '../../../../../core/widgets/glass_card.dart';
// import '../../../data/models/productivity_stats.dart';

// class TaskCategoryChart extends StatefulWidget {
//   final ProductivityStats stats;

//   const TaskCategoryChart({super.key, required this.stats});

//   @override
//   State<TaskCategoryChart> createState() => _TaskCategoryChartState();
// }

// class _TaskCategoryChartState extends State<TaskCategoryChart> {
//   int _touchedIndex = -1;

//   @override
//   Widget build(BuildContext context) {
//     final entries = widget.stats.taskCategories.entries.toList()
//       ..sort((a, b) => b.value.compareTo(a.value));

//     final total = entries.fold<int>(0, (sum, e) => sum + e.value);

//     return SizedBox(
//       height: 340, // Scaled up to 340px to match Completion Trend exactly
//       child: GlassCard(
//         padding: const EdgeInsets.all(20),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Text(
//               'Where Your Tasks Go',
//               style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: AppColors.primary),
//             ),
//             const SizedBox(height: 2),
//             const Text(
//               'All tasks by category',
//               style: TextStyle(fontSize: 11.5, color: AppColors.textMuted),
//             ),
//             const SizedBox(height: 16),
//             if (total == 0)
//               const Expanded(
//                 child: Center(
//                   child: Text('No tasks yet.', style: TextStyle(color: AppColors.textSubtle, fontSize: 12.5)),
//                 ),
//               )
//             else
//               Expanded(
//                 child: Row(
//                   crossAxisAlignment: CrossAxisAlignment.center,
//                   children: [
//                     // Donut Chart proportionally scaled up for the 340px card
//                     SizedBox(
//                       width: 170,
//                       height: 170,
//                       child: PieChart(
//                         PieChartData(
//                           pieTouchData: PieTouchData(
//                             touchCallback: (event, pieTouchResponse) {
//                               setState(() {
//                                 if (!event.isInterestedForInteractions ||
//                                     pieTouchResponse == null ||
//                                     pieTouchResponse.touchedSection == null) {
//                                   _touchedIndex = -1;
//                                   return;
//                                 }
//                                 _touchedIndex = pieTouchResponse.touchedSection!.touchedSectionIndex;
//                               });
//                             },
//                           ),
//                           borderData: FlBorderData(show: false),
//                           sectionsSpace: 2.5,
//                           centerSpaceRadius: 42,
//                           sections: entries.asMap().entries.map((entry) {
//                             final idx = entry.key;
//                             final item = entry.value;
//                             final isTouched = idx == _touchedIndex;
//                             final color = TaskCategoryTokens.getColor(item.key);

//                             return PieChartSectionData(
//                               color: color,
//                               value: item.value.toDouble(),
//                               title: '',
//                               radius: isTouched ? 31 : 25,
//                             );
//                           }).toList(),
//                         ),
//                       ),
//                     ),
//                     const SizedBox(width: 18),

//                     // Centered Legend with comfortable row spacing
//                     Expanded(
//                       child: Column(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         mainAxisSize: MainAxisSize.min,
//                         children: entries.map((e) {
//                           final color = TaskCategoryTokens.getColor(e.key);
//                           final pct = total > 0 ? ((e.value / total) * 100).round() : 0;

//                           return Padding(
//                             padding: const EdgeInsets.symmetric(vertical: 5.5),
//                             child: Row(
//                               children: [
//                                 Container(
//                                   width: 9,
//                                   height: 9,
//                                   decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2.5)),
//                                 ),
//                                 const SizedBox(width: 8),
//                                 Expanded(
//                                   child: Text(
//                                     e.key,
//                                     maxLines: 1,
//                                     overflow: TextOverflow.ellipsis,
//                                     style: const TextStyle(fontSize: 12, color: AppColors.textPrimary),
//                                   ),
//                                 ),
//                                 Text(
//                                   '${e.value}',
//                                   style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textWhite),
//                                 ),
//                                 const SizedBox(width: 8),
//                                 SizedBox(
//                                   width: 32,
//                                   child: Text(
//                                     '$pct%',
//                                     textAlign: TextAlign.right,
//                                     style: const TextStyle(fontSize: 11, color: AppColors.textSubtle),
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           );
//                         }).toList(),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//           ],
//         ),
//       ),
//     );
//   }
// }


// same ui on mobile screen and pc screen version
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/task_category_tokens.dart';
import '../../../../../core/widgets/glass_card.dart';
import '../../../data/models/productivity_stats.dart';

class TaskCategoryChart extends StatefulWidget {
  final ProductivityStats stats;

  const TaskCategoryChart({super.key, required this.stats});

  @override
  State<TaskCategoryChart> createState() => _TaskCategoryChartState();
}

class _TaskCategoryChartState extends State<TaskCategoryChart> {
  int _touchedIndex = -1;

  @override
  Widget build(BuildContext context) {
    final entries = widget.stats.taskCategories.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final total = entries.fold<int>(0, (sum, e) => sum + e.value);

    return SizedBox(
      height: 195, // Compact mobile height instead of 340px
      child: GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Where Your Tasks Go',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primary),
            ),
            const Text(
              'Distribution by category',
              style: TextStyle(fontSize: 10, color: AppColors.textMuted),
            ),
            const SizedBox(height: 8),
            if (total == 0)
              const Expanded(
                child: Center(
                  child: Text('No tasks yet.', style: TextStyle(color: AppColors.textSubtle, fontSize: 11)),
                ),
              )
            else
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 105,
                      height: 105,
                      child: PieChart(
                        PieChartData(
                          pieTouchData: PieTouchData(
                            touchCallback: (event, pieTouchResponse) {
                              setState(() {
                                if (!event.isInterestedForInteractions ||
                                    pieTouchResponse == null ||
                                    pieTouchResponse.touchedSection == null) {
                                  _touchedIndex = -1;
                                  return;
                                }
                                _touchedIndex = pieTouchResponse.touchedSection!.touchedSectionIndex;
                              });
                            },
                          ),
                          borderData: FlBorderData(show: false),
                          sectionsSpace: 2.0,
                          centerSpaceRadius: 26,
                          sections: entries.asMap().entries.map((entry) {
                            final idx = entry.key;
                            final item = entry.value;
                            final isTouched = idx == _touchedIndex;
                            final color = TaskCategoryTokens.getColor(item.key);

                            return PieChartSectionData(
                              color: color,
                              value: item.value.toDouble(),
                              title: '',
                              radius: isTouched ? 20 : 16,
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: entries.map((e) {
                            final color = TaskCategoryTokens.getColor(e.key);
                            final pct = total > 0 ? ((e.value / total) * 100).round() : 0;

                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 2.5),
                              child: Row(
                                children: [
                                  Container(
                                    width: 7,
                                    height: 7,
                                    decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2)),
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      e.key,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontSize: 10.5, color: AppColors.textPrimary),
                                    ),
                                  ),
                                  Text(
                                    '${e.value}',
                                    style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: AppColors.textWhite),
                                  ),
                                  const SizedBox(width: 6),
                                  SizedBox(
                                    width: 28,
                                    child: Text(
                                      '$pct%',
                                      textAlign: TextAlign.right,
                                      style: const TextStyle(fontSize: 9.5, color: AppColors.textSubtle),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}