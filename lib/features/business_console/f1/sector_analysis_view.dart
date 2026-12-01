import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../core/format.dart';
import '../core/page_metrics.dart';
import '../core/glass.dart';
import '../core/theme.dart';
import 'input_panel.dart' show SectorId, sectorLabel;
import 'projection_calc.dart';

/// Flutter port of the four sector views exposed by React's SectorScreens.tsx.
/// All displayed figures are calculated from the same live projection inputs.
class SectorAnalysisView extends StatelessWidget {
  const SectorAnalysisView(
      {super.key, required this.sector, required this.inputs});
  final SectorId sector;
  final ProjectionInputs inputs;

  @override
  Widget build(BuildContext context) {
    final rows = calcMonthlyData(inputs);
    final totalRevenue = rows.fold<double>(0, (a, r) => a + r.revenue);
    final totalExpenses = rows.fold<double>(0, (a, r) => a + r.expenses);
    final totalProfit = rows.fold<double>(0, (a, r) => a + r.netProfit);
    final finalRow = rows.isEmpty ? null : rows.last;
    final firstProfit = rows.indexWhere((r) => r.netProfit >= 0);
    final profitableMonth = firstProfit < 0 ? null : firstProfit + 1;

    String description;
    List<Widget> metrics;
    Widget chart;
    switch (sector) {
      case SectorId.revenue:
        description =
            'Projected revenue trajectory, growth rate, and cumulative revenue over the forecast period.';
        metrics = [
          _metric('CURRENT ARR', formatCurrency((finalRow?.revenue ?? 0) * 12)),
          _metric('PEAK REVENUE MONTH', 'Month ${inputs.forecastMonths}'),
          _metric(
              'AVG MONTHLY GROWTH', '${inputs.growthRate.toStringAsFixed(1)}%'),
          _metric('STARTING MRR', formatCurrency(inputs.startingMRR)),
        ];
        chart = _lineChart(context, rows.map((r) => r.revenue).toList(),
            'REVENUE FORECAST', EW.cPrimary);
        break;
      case SectorId.cost:
        description =
            'Breakdown of COGS, marketing spend, and payroll as stacked cost components per month.';
        metrics = [
          _metric('LARGEST COST DRIVER', _largestCost(inputs)),
          _metric('AVG MONTHLY EXPENSES',
              formatCurrency(rows.isEmpty ? 0 : totalExpenses / rows.length)),
          _metric('EXPENSES / REVENUE',
              '${(totalRevenue == 0 ? 0.0 : totalExpenses / totalRevenue * 100).toStringAsFixed(1)}%'),
          _metric('COGS %', '${inputs.cogsPercent.toStringAsFixed(1)}%'),
        ];
        chart = _costChart(context, rows);
        break;
      case SectorId.profitability:
        description =
            'Gross profit and net profit trajectories with the first profitable month highlighted.';
        metrics = [
          _metric(
              'FIRST PROFITABLE MONTH',
              profitableMonth == null
                  ? 'Not reached'
                  : 'Month $profitableMonth'),
          _metric('AVG NET MARGIN',
              '${(totalRevenue == 0 ? 0.0 : totalProfit / totalRevenue * 100).toStringAsFixed(1)}%'),
          _metric('TOTAL PROFIT (PERIOD)', formatCurrency(totalProfit)),
          _metric(
              'BREAK-EVEN',
              profitableMonth == null
                  ? 'Not reached'
                  : 'Month $profitableMonth'),
        ];
        chart = _profitChart(context, rows, inputs.cogsPercent);
        break;
      case SectorId.cashflow:
        final cumulative = <double>[];
        var running = 0.0;
        for (final r in rows) {
          running += r.netProfit;
          cumulative.add(running);
        }
        final minCashFlow = rows.isEmpty
            ? 0.0
            : rows.map((r) => r.netProfit).reduce((a, b) => a < b ? a : b);
        final peakBurn = rows.indexWhere((r) => r.netProfit == minCashFlow) + 1;
        description =
            'Monthly net cash flows with cumulative cash position showing burn rate and recovery.';
        metrics = [
          _metric('MAX CASH BURN',
              minCashFlow < 0 ? formatCurrency(minCashFlow.abs()) : 'None'),
          _metric('PEAK BURN MONTH', 'M${peakBurn < 1 ? 1 : peakBurn}'),
          _metric(
              'CASH RECOVERY',
              cumulative.isNotEmpty && cumulative.last > 0
                  ? 'Positive'
                  : 'Not in window'),
          _metric('TOTAL CASH GENERATED', formatCurrency(totalProfit)),
        ];
        chart = _lineChart(context,
            cumulative, 'MONTHLY CASH FLOW + CUMULATIVE POSITION', EW.cViolet);
        break;
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        LayoutBuilder(builder: (context, constraints) {
          final heading =
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(sectorLabel(sector), style: EW.t(17, weight: FontWeight.w700)),
            const SizedBox(height: 5),
            Text(description, style: EW.t(12, color: EW.fgMuted, height: 1.5)),
          ]);
          final duration = Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                  color: EW.surface2,
                  borderRadius: BorderRadius.circular(7),
                  border: Border.all(color: EW.hair)),
              child: Text('${inputs.forecastMonths} MONTHS',
                  style: EW.t(10, weight: FontWeight.w700, color: EW.primary)));
          if (constraints.maxWidth < 520) {
            return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [heading, const SizedBox(height: 8), duration]);
          }
          return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: heading),
            const SizedBox(width: 14),
            duration,
          ]);
        }),
        const SizedBox(height: 14),
        LayoutBuilder(builder: (context, constraints) {
          final chartPanel = Container(
              padding: const EdgeInsets.all(16),
              decoration: panelDecoration(),
              child: chart);
          final metricColumn = Column(children: [
            for (final m in metrics)
              Padding(padding: const EdgeInsets.only(bottom: 10), child: m)
          ]);
          if (constraints.maxWidth < 720) {
            return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  chartPanel,
                  const SizedBox(height: 12),
                  metricColumn
                ]);
          }
          return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(flex: 3, child: chartPanel),
            const SizedBox(width: 12),
            Expanded(flex: 1, child: metricColumn),
          ]);
        }),
        const SizedBox(height: 14),
        Container(
            padding: const EdgeInsets.all(16),
            decoration: panelDecoration(),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('MONTHLY DETAIL',
                  style: EW.t(10,
                      weight: FontWeight.w700,
                      color: EW.fgMuted,
                      letterSpacing: .8)),
              const SizedBox(height: 10),
              for (final r in rows)
                Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: LayoutBuilder(builder: (context, constraints) {
                      if (constraints.maxWidth < 560) {
                        return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('MONTH ${r.month}',
                                  style: EW.t(10,
                                      weight: FontWeight.w700,
                                      color: EW.fgMuted)),
                              const SizedBox(height: 4),
                              Text('Revenue  ${formatCurrency(r.revenue)}',
                                  style: EW.t(11)),
                              Text('Expenses  ${formatCurrency(r.expenses)}',
                                  style: EW.t(11, color: EW.fgMuted)),
                              Text('Net profit  ${formatCurrency(r.netProfit)}',
                                  style: EW.t(11,
                                      weight: FontWeight.w600,
                                      color: r.netProfit >= 0
                                          ? EW.cSuccess
                                          : EW.cError)),
                            ]);
                      }
                      return Row(children: [
                        SizedBox(
                            width: 42,
                            child: Text('M${r.month}',
                                style: EW.t(11, color: EW.fgMuted))),
                        Expanded(
                            child: Text('Revenue  ${formatCurrency(r.revenue)}',
                                style: EW.t(11))),
                        Expanded(
                            child: Text(
                                'Expenses  ${formatCurrency(r.expenses)}',
                                style: EW.t(11, color: EW.fgMuted))),
                        Expanded(
                            child: Text(
                                'Net profit  ${formatCurrency(r.netProfit)}',
                                style: EW.t(11,
                                    weight: FontWeight.w600,
                                    color: r.netProfit >= 0
                                        ? EW.cSuccess
                                        : EW.cError))),
                      ]);
                    })),
            ])),
      ]),
    );
  }

  Widget _metric(String label, String value) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(13),
        decoration: panelDecoration(),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label,
              style: EW.t(9,
                  weight: FontWeight.w700,
                  color: EW.fgMuted,
                  letterSpacing: .55)),
          const SizedBox(height: 8),
          Text(value,
              style: EW.t(17, weight: FontWeight.w700, color: EW.primary)),
        ]),
      );

  String _largestCost(ProjectionInputs i) {
    final cogs = (i.startingMRR * i.cogsPercent / 100);
    if (i.payroll >= i.marketingSpend && i.payroll >= cogs) return 'Payroll';
    if (i.marketingSpend >= cogs) return 'Marketing';
    return 'COGS';
  }

  Widget _lineChart(
          BuildContext context, List<double> values, String title, Color color) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title,
            style: EW.t(10,
                weight: FontWeight.w700, color: EW.fgMuted, letterSpacing: .7)),
        const SizedBox(height: 14),
        SizedBox(
            height: EllyPageSizing.chartHeight(context, fraction: .21, min: 150, max: 225),
            child: LineChart(LineChartData(
              gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (_) =>
                      const FlLine(color: EW.grid, dashArray: [3, 3])),
              borderData: FlBorderData(show: false),
              titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 55,
                          getTitlesWidget: (v, _) => Text(formatCurrency(v),
                              style: EW.t(9, color: EW.fgMuted)))),
                  rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                          showTitles: true,
                          interval: values.length > 8 ? 2 : 1,
                          getTitlesWidget: (v, _) => Text('M${v.toInt() + 1}',
                              style: EW.t(9, color: EW.fgMuted))))),
              lineBarsData: [
                LineChartBarData(
                    spots: [
                      for (var i = 0; i < values.length; i++)
                        FlSpot(i.toDouble(), values[i])
                    ],
                    isCurved: true,
                    color: color,
                    barWidth: 2.5,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                        show: true, color: color.withValues(alpha: .10)))
              ],
            ))),
      ]);

  Widget _costChart(BuildContext context, List<MonthRow> rows) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('STACKED EXPENSES BY MONTH',
            style: EW.t(10,
                weight: FontWeight.w700, color: EW.fgMuted, letterSpacing: .7)),
        const SizedBox(height: 14),
        SizedBox(
            height: EllyPageSizing.chartHeight(context, fraction: .21, min: 150, max: 225),
            child: BarChart(BarChartData(
              gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (_) =>
                      const FlLine(color: EW.grid, dashArray: [3, 3])),
              borderData: FlBorderData(show: false),
              titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 52,
                          getTitlesWidget: (v, _) => Text(formatCurrency(v),
                              style: EW.t(9, color: EW.fgMuted)))),
                  rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (v, _) => Text('M${v.toInt() + 1}',
                              style: EW.t(9, color: EW.fgMuted))))),
              barGroups: [
                for (var i = 0; i < rows.length; i++)
                  BarChartGroupData(x: i, barRods: [
                    BarChartRodData(
                        toY: rows[i].revenue * inputs.cogsPercent / 100 +
                            inputs.marketingSpend +
                            inputs.payroll,
                        rodStackItems: [
                          BarChartRodStackItem(
                              0,
                              rows[i].revenue * inputs.cogsPercent / 100,
                              EW.cError),
                          BarChartRodStackItem(
                              rows[i].revenue * inputs.cogsPercent / 100,
                              rows[i].revenue * inputs.cogsPercent / 100 +
                                  inputs.marketingSpend,
                              EW.primary),
                          BarChartRodStackItem(
                              rows[i].revenue * inputs.cogsPercent / 100 +
                                  inputs.marketingSpend,
                              rows[i].revenue * inputs.cogsPercent / 100 +
                                  inputs.marketingSpend +
                                  inputs.payroll,
                              EW.cViolet)
                        ],
                        width: 14)
                  ])
              ],
            ))),
        const SizedBox(height: 12),
        Wrap(spacing: 14, children: [
          _legend(EW.cError, 'COGS'),
          _legend(EW.primary, 'Marketing'),
          _legend(EW.cViolet, 'Payroll')
        ]),
      ]);

  Widget _profitChart(
          BuildContext context, List<MonthRow> rows, double cogsPct) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('PROFIT TRAJECTORY',
            style: EW.t(10,
                weight: FontWeight.w700, color: EW.fgMuted, letterSpacing: .7)),
        const SizedBox(height: 14),
        SizedBox(
            height: EllyPageSizing.chartHeight(context, fraction: .21, min: 150, max: 225),
            child: LineChart(LineChartData(
                gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    getDrawingHorizontalLine: (_) =>
                        const FlLine(color: EW.grid, dashArray: [3, 3])),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 52,
                            getTitlesWidget: (v, _) => Text(formatCurrency(v),
                                style: EW.t(9, color: EW.fgMuted)))),
                    rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                            showTitles: true,
                            interval: rows.length > 8 ? 2 : 1,
                            getTitlesWidget: (v, _) =>
                                Text('M${v.toInt() + 1}', style: EW.t(9, color: EW.fgMuted))))),
                lineBarsData: [
                  LineChartBarData(
                      spots: [
                        for (var i = 0; i < rows.length; i++)
                          FlSpot(i.toDouble(),
                              rows[i].revenue * (1 - cogsPct / 100))
                      ],
                      isCurved: true,
                      color: EW.primary,
                      barWidth: 2.5,
                      dotData: const FlDotData(show: false)),
                  LineChartBarData(
                      spots: [
                        for (var i = 0; i < rows.length; i++)
                          FlSpot(i.toDouble(), rows[i].netProfit)
                      ],
                      isCurved: true,
                      color: EW.cSuccess,
                      barWidth: 2.5,
                      dotData: const FlDotData(show: false),
                      belowBarData: BarAreaData(
                          show: true,
                          color: EW.cSuccess.withValues(alpha: .10)))
                ]))),
        const SizedBox(height: 12),
        Wrap(spacing: 14, children: [
          _legend(EW.primary, 'Gross Profit'),
          _legend(EW.cSuccess, 'Net Profit')
        ]),
      ]);

  Widget _legend(Color c, String label) =>
      Row(mainAxisSize: MainAxisSize.min, children: [
        Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: c, shape: BoxShape.circle)),
        const SizedBox(width: 5),
        Text(label, style: EW.t(10, color: EW.fgMuted))
      ]);
}
