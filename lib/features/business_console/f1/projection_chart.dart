import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../core/format.dart';
import '../core/page_metrics.dart';
import '../core/theme.dart';
import 'projection_calc.dart';
import 'projection_store.dart';

// Chart line colour aliases (same as ProjectionChart.tsx)
const _cRevenue = EW.cPrimary;
const _cProphet = EW.cViolet;
const _cExpenses = EW.cError;
const _cProfit = EW.cSuccess;

const _monthNames = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec'
];

/// `Jan 24` â€” equivalent of toLocaleDateString("en-US", {month:"short", year:"2-digit"}).
String _fmtDs(String ds) {
  final d = DateTime.tryParse(ds);
  if (d == null) return ds;
  return '${_monthNames[d.month - 1]} ${(d.year % 100).toString().padLeft(2, '0')}';
}

class _Series {
  const _Series(this.name, this.color);
  final String name;
  final Color color;
}

class ProjectionChart extends StatelessWidget {
  const ProjectionChart({
    super.key,
    required this.data,
    this.historical,
    this.prophetForecast,
    this.sliderForecast,
  });
  final List<MonthRow> data;
  final List<HistoricalPoint>? historical;
  final List<ProphetPoint>? prophetForecast;
  final List<SliderForecastPoint>? sliderForecast;

  @override
  Widget build(BuildContext context) {
    final hasApi = historical != null &&
        historical!.isNotEmpty &&
        sliderForecast != null &&
        sliderForecast!.isNotEmpty;
    final chart = hasApi ? _apiChart(context) : _fallbackChart(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 360) return chart;

        // Keep the chart's plot and legend readable in the narrow results
        // pane, while allowing the dashboard itself to stay phone-width.
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(width: 360, child: chart),
        );
      },
    );
  }

  // â”€â”€ shared pieces â”€â”€
  static Widget _legendDot(Color c) => Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(shape: BoxShape.circle, color: c));

  static FlTitlesData _titles(List<String> names, double interval) =>
      FlTitlesData(
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles:
            const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 55,
            getTitlesWidget: (v, meta) => Padding(
              padding: const EdgeInsets.only(right: 6),
              child: Text(formatCurrency(v),
                  textAlign: TextAlign.right, style: EW.t(11, color: EW.cAxis)),
            ),
          ),
        ),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 24,
            interval: interval,
            getTitlesWidget: (v, meta) {
              final i = v.round();
              if ((v - i).abs() > 0.001 || i < 0 || i >= names.length) {
                return const SizedBox.shrink();
              }
              return Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(names[i], style: EW.t(10, color: EW.cAxis)),
              );
            },
          ),
        ),
      );

  static FlGridData get _grid => FlGridData(
        show: true,
        drawVerticalLine: false,
        getDrawingHorizontalLine: (_) =>
            const FlLine(color: EW.grid, strokeWidth: 1, dashArray: [3, 3]),
      );

  static LineTouchData _touch(List<String> names, Map<int, _Series> byBar) =>
      LineTouchData(
        handleBuiltInTouches: true,
        touchTooltipData: LineTouchTooltipData(
          getTooltipColor: (_) => EW.cTooltipBg,
          tooltipBorderRadius: BorderRadius.circular(8),
          tooltipPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          fitInsideHorizontally: true,
          getTooltipItems: (spots) {
            var first = true;
            return spots.map((s) {
              final series = byBar[s.barIndex];
              if (series == null) return null; // hidden band helper lines
              final head =
                  first && s.x.round() >= 0 && s.x.round() < names.length
                      ? '${names[s.x.round()]}\n'
                      : '';
              first = false;
              return LineTooltipItem(
                '$head${series.name}: ${formatCurrency(s.y)}',
                EW.t(12, color: series.color),
              );
            }).toList();
          },
        ),
      );

  // â”€â”€ API (Prophet) chart â”€â”€
  Widget _apiChart(BuildContext context) {
    final hist = historical!.length > 6
        ? historical!.sublist(historical!.length - 6)
        : historical!;
    final fc = sliderForecast!;
    final names = <String>[
      ...hist.map((h) => _fmtDs(h.ds)),
      ...fc.map((s) => _fmtDs(s.ds)),
    ];
    final h = hist.length;

    final histSpots = [
      for (var i = 0; i < h; i++) FlSpot(i.toDouble(), hist[i].revenue)
    ];
    final sliderRev = [
      for (var i = 0; i < fc.length; i++)
        FlSpot((h + i).toDouble(), fc[i].revenue)
    ];
    final sliderExp = [
      for (var i = 0; i < fc.length; i++)
        FlSpot((h + i).toDouble(), fc[i].expenses)
    ];
    final net = [
      for (var i = 0; i < fc.length; i++)
        FlSpot((h + i).toDouble(), fc[i].netProfit)
    ];

    final prophetSpots = <FlSpot>[];
    final lower = <FlSpot>[];
    final upper = <FlSpot>[];
    for (var i = 0; i < fc.length; i++) {
      final idx = prophetForecast?.indexWhere((p) => p.ds == fc[i].ds) ?? -1;
      if (idx < 0) continue;
      final p = prophetForecast![idx];
      final x = (h + i).toDouble();
      prophetSpots.add(FlSpot(x, p.revenue));
      lower.add(FlSpot(x, p.yhatLower));
      upper.add(FlSpot(x, p.yhatUpper));
    }

    LineChartBarData line(List<FlSpot> spots, Color c,
            {double w = 2,
            List<int>? dash,
            BarAreaData? area,
            bool hidden = false}) =>
        LineChartBarData(
          spots: spots,
          isCurved: true,
          curveSmoothness: 0.25,
          preventCurveOverShooting: true,
          color: hidden ? Colors.transparent : c,
          barWidth: hidden ? 0 : w,
          dashArray: dash,
          dotData: const FlDotData(show: false),
          belowBarData: area ?? BarAreaData(show: false),
        );

    // Index map used by the tooltip (null â‡’ helper line, no tooltip row).
    final bars = <LineChartBarData>[];
    final byBar = <int, _Series>{};
    int add(LineChartBarData b, [_Series? s]) {
      bars.add(b);
      if (s != null) byBar[bars.length - 1] = s;
      return bars.length - 1;
    }

    add(line(histSpots, EW.cHist),
        const _Series('Historical Revenue', EW.cHist));
    int? lo, hi;
    if (prophetSpots.isNotEmpty) {
      lo = add(line(lower, _cProphet, hidden: true));
      hi = add(line(upper, _cProphet, hidden: true));
      add(line(prophetSpots, _cProphet, w: 1.5, dash: [5, 3]),
          const _Series('Prophet Baseline', _cProphet));
    }
    add(line(sliderRev, _cRevenue),
        const _Series('Your Forecast (Revenue)', _cRevenue));
    add(line(sliderExp, _cExpenses), const _Series('Expenses', _cExpenses));
    add(
      line(net, _cProfit,
          area: BarAreaData(
            show: true,
            color: EW.o(_cProfit, 0.08),
            cutOffY: 0,
            applyCutOffY: true,
          )),
      const _Series('Net Profit', _cProfit),
    );

    final interval = (names.length / 8).floor().clamp(1, 1000).toDouble();
    const legend = [
      (EW.cHist, 'Historical Revenue', 'dot'),
      (_cProphet, 'Prophet Baseline', 'dash'),
      (_cProphet, 'Prophet Confidence Band', 'band'),
      (_cRevenue, 'Your Forecast (Revenue)', 'dot'),
      (_cExpenses, 'Expenses', 'dot'),
      (_cProfit, 'Net Profit', 'dot'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: EllyPageSizing.chartHeight(context, fraction: .22, min: 155, max: 230),
          child: Padding(
            padding: const EdgeInsets.only(top: 8, right: 8),
            child: LineChart(
              LineChartData(
                minX: 0,
                maxX: (names.length - 1).toDouble(),
                lineBarsData: bars,
                betweenBarsData: (lo != null && hi != null)
                    ? [
                        BetweenBarsData(
                            fromIndex: lo,
                            toIndex: hi,
                            color: EW.o(_cProphet, 0.14))
                      ]
                    : [],
                gridData: _grid,
                borderData: FlBorderData(show: false),
                titlesData: _titles(names, interval),
                lineTouchData: _touch(names, byBar),
                extraLinesData: ExtraLinesData(
                  verticalLines: [
                    VerticalLine(
                      x: (h - 1).toDouble(),
                      color: EW.primary,
                      strokeWidth: 1,
                      dashArray: [4, 4],
                      label: VerticalLineLabel(
                        show: true,
                        alignment: Alignment.topRight,
                        style: EW.t(10, color: EW.cAxis),
                        labelResolver: (_) => 'Today',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(left: 55, top: 10),
          child: Wrap(
            spacing: 20,
            runSpacing: 4,
            children: [
              for (final (color, label, kind) in legend)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (kind == 'band')
                      Container(
                        width: 14,
                        height: 8,
                        decoration: BoxDecoration(
                            color: EW.o(color, 0.25),
                            borderRadius: BorderRadius.circular(2)),
                      )
                    else if (kind == 'dash')
                      Opacity(
                        opacity: 0.8,
                        child: Row(children: [
                          for (var i = 0; i < 3; i++) ...[
                            Container(width: 3, height: 2, color: color),
                            if (i < 2) const SizedBox(width: 1.5),
                          ],
                        ]),
                      )
                    else
                      _legendDot(color),
                    const SizedBox(width: 6),
                    Text(label, style: EW.t(11, color: EW.fgMuted)),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }

  // â”€â”€ Fallback: local-math chart â”€â”€
  Widget _fallbackChart(BuildContext context) {
    final names = [for (final r in data) 'M${r.month}'];
    List<FlSpot> spots(double Function(MonthRow) f) => [
          for (var i = 0; i < data.length; i++)
            FlSpot(i.toDouble(), f(data[i]).roundToDouble())
        ];

    LineChartBarData line(List<FlSpot> s, Color c, {BarAreaData? area}) =>
        LineChartBarData(
          spots: s,
          isCurved: true,
          curveSmoothness: 0.25,
          preventCurveOverShooting: true,
          color: c,
          barWidth: 2,
          dotData: const FlDotData(show: false),
          belowBarData: area ?? BarAreaData(show: false),
        );

    final bars = [
      line(spots((r) => r.revenue), _cRevenue),
      line(spots((r) => r.expenses), _cExpenses),
      line(spots((r) => r.netProfit), _cProfit,
          area: BarAreaData(
              show: true,
              color: EW.o(_cProfit, 0.08),
              cutOffY: 0,
              applyCutOffY: true)),
    ];
    const byBar = {
      0: _Series('Revenue', _cRevenue),
      1: _Series('Expenses', _cExpenses),
      2: _Series('Net Profit', _cProfit),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: EllyPageSizing.chartHeight(context, fraction: .20, min: 145, max: 215),
          child: Padding(
            padding: const EdgeInsets.only(top: 8, right: 8),
            child: LineChart(
              LineChartData(
                minX: 0,
                maxX: (names.length - 1).clamp(1, 1000).toDouble(),
                lineBarsData: bars,
                gridData: _grid,
                borderData: FlBorderData(show: false),
                titlesData: _titles(names, 1),
                lineTouchData: _touch(names, byBar),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(left: 55, top: 8),
          child: Wrap(
            spacing: 20,
            children: [
              for (final (c, l) in const [
                (_cRevenue, 'Revenue'),
                (_cExpenses, 'Expenses'),
                (_cProfit, 'Net Profit'),
              ])
                Row(mainAxisSize: MainAxisSize.min, children: [
                  _legendDot(c),
                  const SizedBox(width: 6),
                  Text(l, style: EW.t(11, color: EW.fgMuted)),
                ]),
            ],
          ),
        ),
      ],
    );
  }
}
