import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/format.dart';
import '../core/theme.dart';
import '../f1/projection_calc.dart';
import '../f1/projection_store.dart';

enum _Sev { warn, info, ok }

class _Hint {
  const _Hint(this.severity, this.text);
  final _Sev severity;
  final String text;
}

List<_Hint> _buildHints(double growthRate, double churnRate, double cogsPercent,
    double startingMRR, int forecastMonths, double marketingSpend,
    double payroll, double avgRevenue) {
  final hints = <_Hint>[];
  if (startingMRR < 5000) {
    hints.add(_Hint(_Sev.warn,
        'Starting MRR of ${formatCurrency(startingMRR)} is very low — projections at this level have high uncertainty.'));
  }
  if (forecastMonths > 18) {
    hints.add(_Hint(_Sev.info,
        'Forecasting $forecastMonths months out reduces accuracy significantly. Consider using 12 months for planning.'));
  }
  if (growthRate > 15) {
    hints.add(_Hint(_Sev.warn,
        'Growth rate of ${num0(growthRate)}% is ambitious — validate with at least 2 months of historical data before sharing with investors.'));
  }
  if (churnRate > 5) {
    hints.add(_Hint(_Sev.warn,
        'Churn at ${num0(churnRate)}% is significantly offsetting growth. Review retention before scaling acquisition.'));
  }
  if (avgRevenue > 0 && (marketingSpend / avgRevenue) * 100 > 20) {
    hints.add(_Hint(_Sev.warn,
        'Marketing spend is ${((marketingSpend / avgRevenue) * 100).toStringAsFixed(0)}% of average revenue — above the recommended 20% threshold.'));
  }
  if (avgRevenue > 0 && (payroll / avgRevenue) * 100 > 60) {
    hints.add(_Hint(_Sev.warn,
        'Payroll is ${((payroll / avgRevenue) * 100).toStringAsFixed(0)}% of average revenue. Consider whether headcount is right-sized for current MRR.'));
  }
  if (cogsPercent > 50) {
    hints.add(_Hint(_Sev.warn,
        'COGS at ${num0(cogsPercent)}% leaves thin gross margins. Review supplier costs or pricing strategy.'));
  }
  if (hints.isEmpty) {
    hints.add(_Hint(_Sev.ok,
        'Growth at ${num0(growthRate)}%/mo with ${num0(churnRate)}% churn looks well-balanced for early-stage SaaS.'));
  }
  final sorted = [
    ...hints.where((h) => h.severity == _Sev.warn),
    ...hints.where((h) => h.severity != _Sev.warn),
  ];
  return sorted.take(3).toList();
}

List<String> _buildRecommendations(double growthRate, double churnRate,
    double cogsPercent, int? breakeven, int forecastMonths, int savedCount) {
  final recs = <String>[];
  if (breakeven == null) {
    recs.add('No break-even in sight — try reducing payroll or marketing spend, or increasing your starting MRR.');
  }
  if (churnRate > 5) {
    recs.add('Churn above 5% suggests retention work should precede scaling marketing spend.');
  }
  if (cogsPercent > 50) {
    recs.add('COGS above 50% — review supplier costs or consider a pricing strategy change.');
  }
  if (growthRate > 20) {
    recs.add('Growth above 20% is strong — stress test by loading the Bear scenario before presenting to investors.');
  }
  if (recs.isEmpty && savedCount == 0) {
    recs.add('Everything looks healthy. Save this configuration as a custom scenario to preserve it.');
  }
  if (recs.isEmpty) {
    recs.add('Configuration looks healthy. Run a Sensitivity Analysis to explore growth vs churn trade-offs.');
  }
  return recs.take(3).toList();
}

class AIHintBlock extends StatefulWidget {
  const AIHintBlock({super.key});
  @override
  State<AIHintBlock> createState() => _AIHintBlockState();
}

class _AIHintBlockState extends State<AIHintBlock> {
  bool _open = true;

  @override
  Widget build(BuildContext context) {
    final s = context.watch<ProjectionStore>();
    final inp = s.inputs;
    final data = calcMonthlyData(inp);
    final breakeven = calcBreakeven(inp);
    final arr = calcARR(inp);
    final avgRevenue =
        data.isNotEmpty ? data.fold<double>(0, (a, r) => a + r.revenue) / data.length : 0.0;
    final effectiveGrowth = ((1 + s.growthRate / 100) * (1 - s.churnRate / 100) - 1) * 100;

    final hints = _buildHints(s.growthRate, s.churnRate, s.cogsPercent, s.startingMRR,
        s.forecastMonths, s.marketingSpend, s.payroll, avgRevenue);
    final recs = _buildRecommendations(s.growthRate, s.churnRate, s.cogsPercent,
        breakeven, s.forecastMonths, s.savedScenarios.length);

    Color hintColor(_Sev v) =>
        v == _Sev.warn ? EW.cWarning : v == _Sev.ok ? EW.cSuccess : EW.fgMuted;
    String icon(_Sev v) => v == _Sev.warn ? '⚠' : v == _Sev.ok ? '✓' : 'ℹ';

    final body = EW.t(11, color: EW.o(EW.fg, 0.7), height: 1.6);

    Widget section(String title, Widget child) => Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: const BoxDecoration(border: Border(top: BorderSide(color: EW.hair))),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title.toUpperCase(),
                  style: EW.t(9, weight: FontWeight.w700, color: EW.o(EW.fgMuted, 0.7), letterSpacing: 0.9)),
              const SizedBox(height: 7),
              child,
            ],
          ),
        );

    return Container(
      decoration: const BoxDecoration(
        border: Border(left: BorderSide(color: EW.primary, width: 2)),
        borderRadius: BorderRadius.only(topRight: Radius.circular(6), bottomRight: Radius.circular(6)),
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.only(topRight: Radius.circular(6), bottomRight: Radius.circular(6)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => setState(() => _open = !_open),
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                child: Container(
                  color: EW.w(0.06),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('ELLY INSIGHTS',
                          style: EW.t(10, weight: FontWeight.w700, color: EW.primary, letterSpacing: 1)),
                      Text(_open ? '▲' : '▼',
                          style: EW.t(10, color: EW.o(EW.fgMuted, 0.7))),
                    ],
                  ),
                ),
              ),
            ),
            if (_open)
              Container(
                color: EW.w(0.05),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    section(
                      'Configuration Assessment',
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (final h in hints)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Text('${icon(h.severity)} ${h.text}',
                                  style: EW.t(11, color: hintColor(h.severity), height: 1.6)),
                            ),
                        ],
                      ),
                    ),
                    section(
                      'Growth Trajectory',
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text.rich(TextSpan(style: body, children: [
                            TextSpan(text: 'At ${num0(s.growthRate)}% growth and ${num0(s.churnRate)}% churn, net effective growth is '),
                            TextSpan(
                              text: '${effectiveGrowth.toStringAsFixed(2)}%/mo',
                              style: EW.t(11, weight: FontWeight.w600,
                                  color: effectiveGrowth > 0 ? EW.cSuccess : EW.cError, height: 1.6),
                            ),
                            const TextSpan(text: '.'),
                          ])),
                          const SizedBox(height: 4),
                          Text.rich(TextSpan(style: body, children: [
                            const TextSpan(text: 'Projected to reach '),
                            TextSpan(
                              text: '${formatCurrency(arr)} ARR',
                              style: EW.t(11, weight: FontWeight.w600, color: EW.primary, height: 1.6),
                            ),
                            TextSpan(text: ' by Month ${s.forecastMonths}.'),
                          ])),
                          const SizedBox(height: 4),
                          breakeven != null
                              ? Text.rich(TextSpan(style: body, children: [
                                  const TextSpan(text: 'Break-even occurs in '),
                                  TextSpan(
                                    text: 'Month $breakeven',
                                    style: EW.t(11, weight: FontWeight.w600, color: EW.cSuccess, height: 1.6),
                                  ),
                                  const TextSpan(text: '.'),
                                ]))
                              : Text('Break-even not reached in this window.',
                                  style: EW.t(11, color: EW.cError, height: 1.6)),
                        ],
                      ),
                    ),
                    section(
                      'Recommended Next Steps',
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (final r in recs)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Text.rich(TextSpan(
                                style: EW.t(11, color: EW.fgMuted, height: 1.6),
                                children: [
                                  TextSpan(text: '→ ', style: EW.t(11, color: EW.primary, height: 1.6)),
                                  TextSpan(text: r),
                                ],
                              )),
                            ),
                        ],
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
