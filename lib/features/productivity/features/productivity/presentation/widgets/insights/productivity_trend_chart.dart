// import 'package:fl_chart/fl_chart.dart';
// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import '../../../../../core/theme/app_colors.dart';
// import '../../../../../core/utils/date_helpers.dart';
// import '../../../../../core/widgets/glass_card.dart';
// import '../../../data/models/productivity_stats.dart';

// class ProductivityTrendChart extends StatelessWidget {
//   final ProductivityStats stats;

//   const ProductivityTrendChart({super.key, required this.stats});

//   @override
//   Widget build(BuildContext context) {
//     final thisWeekCounts = stats.completionCountsThisWeek;
//     final lastWeekCounts = stats.completionCountsPreviousWeek;
//     final hasData = thisWeekCounts.any((c) => c > 0) || lastWeekCounts.any((c) => c > 0);

//     final startDate = DateHelpers.parseApiDate(stats.periodStart) ??
//         DateTime.now().subtract(const Duration(days: 6));

//     final thisWeekSpots = <FlSpot>[];
//     final lastWeekSpots = <FlSpot>[];
//     double maxY = 4.0;

//     for (int i = 0; i < 7; i++) {
//       final tw = i < thisWeekCounts.length ? thisWeekCounts[i].toDouble() : 0.0;
//       final lw = i < lastWeekCounts.length ? lastWeekCounts[i].toDouble() : 0.0;
//       thisWeekSpots.add(FlSpot(i.toDouble(), tw));
//       lastWeekSpots.add(FlSpot(i.toDouble(), lw));
//       if (tw > maxY) maxY = tw;
//       if (lw > maxY) maxY = lw;
//     }

//     return SizedBox(
//       height: 340, // Scaled up to 340px to eliminate bottom gap
//       child: GlassCard(
//         padding: const EdgeInsets.all(20),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Text(
//               'Completion Trend',
//               style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: AppColors.primary),
//             ),
//             const SizedBox(height: 2),
//             const Text(
//               'Tasks completed per day, this week against last',
//               style: TextStyle(fontSize: 11.5, color: AppColors.textMuted),
//             ),
//             const SizedBox(height: 16),
//             if (!hasData)
//               const Expanded(
//                 child: Center(
//                   child: Text(
//                     'No completions in the last two weeks.',
//                     style: TextStyle(color: AppColors.textSubtle, fontSize: 12.5),
//                   ),
//                 ),
//               )
//             else ...[
//               Expanded(
//                 child: LineChart(
//                   LineChartData(
//                     minX: 0,
//                     maxX: 6,
//                     minY: 0,
//                     maxY: (maxY + 1).ceilToDouble(),
//                     gridData: const FlGridData(
//                       show: true,
//                       drawVerticalLine: false,
//                       horizontalInterval: 1,
//                       getDrawingHorizontalLine: _gridLine,
//                     ),
//                     titlesData: FlTitlesData(
//                       rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
//                       topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
//                       leftTitles: AxisTitles(
//                         sideTitles: SideTitles(
//                           showTitles: true,
//                           interval: (maxY / 4).clamp(1.0, 10.0),
//                           reservedSize: 24,
//                           getTitlesWidget: (val, _) => Text(
//                             val.toInt().toString(),
//                             style: const TextStyle(color: AppColors.textMuted, fontSize: 10),
//                           ),
//                         ),
//                       ),
//                       bottomTitles: AxisTitles(
//                         sideTitles: SideTitles(
//                           showTitles: true,
//                           interval: 1.0,
//                           getTitlesWidget: (val, _) {
//                             final idx = val.toInt();
//                             if (val != idx.toDouble() || idx < 0 || idx > 6) {
//                               return const SizedBox.shrink();
//                             }
//                             final day = startDate.add(Duration(days: idx));
//                             return Padding(
//                               padding: const EdgeInsets.only(top: 8.0),
//                               child: Text(
//                                 DateFormat('E').format(day),
//                                 style: const TextStyle(color: AppColors.textMuted, fontSize: 10.5),
//                               ),
//                             );
//                           },
//                         ),
//                       ),
//                     ),
//                     borderData: FlBorderData(show: false),
//                     lineBarsData: [
//                       LineChartBarData(
//                         spots: lastWeekSpots,
//                         isCurved: true,
//                         color: AppColors.chartHist,
//                         barWidth: 2,
//                         dashArray: [5, 4],
//                         dotData: const FlDotData(show: true),
//                       ),
//                       LineChartBarData(
//                         spots: thisWeekSpots,
//                         isCurved: true,
//                         color: AppColors.primary,
//                         barWidth: 2.5,
//                         dotData: const FlDotData(show: true),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 12),
//               const Row(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   _LegendItem(color: AppColors.chartHist, label: 'Last week', isDashed: true),
//                   SizedBox(width: 20),
//                   _LegendItem(color: AppColors.primary, label: 'This week', isDashed: false),
//                 ],
//               ),
//             ],
//           ],
//         ),
//       ),
//     );
//   }

//   static FlLine _gridLine(double _) => const FlLine(color: AppColors.chartGrid, strokeWidth: 1);
// }

// class _LegendItem extends StatelessWidget {
//   final Color color;
//   final String label;
//   final bool isDashed;

//   const _LegendItem({required this.color, required this.label, required this.isDashed});

//   @override
//   Widget build(BuildContext context) {
//     return Row(
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         Container(
//           width: 14,
//           height: 2.5,
//           decoration: BoxDecoration(
//             color: color,
//             borderRadius: BorderRadius.circular(2),
//           ),
//         ),
//         const SizedBox(width: 6),
//         Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
//       ],
//     );
//   }
// }



// same ui on mobile screen and pc screen version
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/utils/date_helpers.dart';
import '../../../../../core/widgets/glass_card.dart';
import '../../../data/models/productivity_stats.dart';

class ProductivityTrendChart extends StatelessWidget {
  final ProductivityStats stats;

  const ProductivityTrendChart({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
    final thisWeekCounts = stats.completionCountsThisWeek;
    final lastWeekCounts = stats.completionCountsPreviousWeek;
    final hasData = thisWeekCounts.any((c) => c > 0) || lastWeekCounts.any((c) => c > 0);

    final startDate = DateHelpers.parseApiDate(stats.periodStart) ??
        DateTime.now().subtract(const Duration(days: 6));

    final thisWeekSpots = <FlSpot>[];
    final lastWeekSpots = <FlSpot>[];
    double maxY = 4.0;

    for (int i = 0; i < 7; i++) {
      final tw = i < thisWeekCounts.length ? thisWeekCounts[i].toDouble() : 0.0;
      final lw = i < lastWeekCounts.length ? lastWeekCounts[i].toDouble() : 0.0;
      thisWeekSpots.add(FlSpot(i.toDouble(), tw));
      lastWeekSpots.add(FlSpot(i.toDouble(), lw));
      if (tw > maxY) maxY = tw;
      if (lw > maxY) maxY = lw;
    }

    return SizedBox(
      height: 195, // Compact mobile height instead of 340px
      child: GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Completion Trend',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primary),
                    ),
                    Text(
                      'This week vs last week',
                      style: TextStyle(fontSize: 10, color: AppColors.textMuted),
                    ),
                  ],
                ),
                const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _LegendItem(color: AppColors.chartHist, label: 'Last wk', isDashed: true),
                    SizedBox(width: 10),
                    _LegendItem(color: AppColors.primary, label: 'This wk', isDashed: false),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (!hasData)
              const Expanded(
                child: Center(
                  child: Text(
                    'No completions in the last two weeks.',
                    style: TextStyle(color: AppColors.textSubtle, fontSize: 11),
                  ),
                ),
              )
            else
              Expanded(
                child: LineChart(
                  LineChartData(
                    minX: 0,
                    maxX: 6,
                    minY: 0,
                    maxY: (maxY + 1).ceilToDouble(),
                    gridData: const FlGridData(
                      show: true,
                      drawVerticalLine: false,
                      horizontalInterval: 1,
                      getDrawingHorizontalLine: _gridLine,
                    ),
                    titlesData: FlTitlesData(
                      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          interval: (maxY / 3).clamp(1.0, 10.0),
                          reservedSize: 18,
                          getTitlesWidget: (val, _) => Text(
                            val.toInt().toString(),
                            style: const TextStyle(color: AppColors.textMuted, fontSize: 9),
                          ),
                        ),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          interval: 1.0,
                          getTitlesWidget: (val, _) {
                            final idx = val.toInt();
                            if (val != idx.toDouble() || idx < 0 || idx > 6) {
                              return const SizedBox.shrink();
                            }
                            final day = startDate.add(Duration(days: idx));
                            return Padding(
                              padding: const EdgeInsets.only(top: 4.0),
                              child: Text(
                                DateFormat('E').format(day).substring(0, 1),
                                style: const TextStyle(color: AppColors.textMuted, fontSize: 9.5),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    borderData: FlBorderData(show: false),
                    lineBarsData: [
                      LineChartBarData(
                        spots: lastWeekSpots,
                        isCurved: true,
                        color: AppColors.chartHist,
                        barWidth: 1.8,
                        dashArray: [4, 3],
                        dotData: const FlDotData(show: false),
                      ),
                      LineChartBarData(
                        spots: thisWeekSpots,
                        isCurved: true,
                        color: AppColors.primary,
                        barWidth: 2.2,
                        dotData: const FlDotData(show: true),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  static FlLine _gridLine(double _) => const FlLine(color: AppColors.chartGrid, strokeWidth: 0.8);
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  final bool isDashed;

  const _LegendItem({required this.color, required this.label, required this.isDashed});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 2,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 9.5, color: AppColors.textMuted)),
      ],
    );
  }
}