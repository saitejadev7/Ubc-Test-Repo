import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme.dart';
import 'projection_calc.dart';
import 'projection_store.dart';

class _Alert {
  const _Alert(this.id, this.critical, this.title, this.description);
  final String id, title, description;
  final bool critical;
}

String _n(double v) =>
    v == v.roundToDouble() ? v.toInt().toString() : v.toString();

List<_Alert> _detectAlerts(
    double growthRate,
    double churnRate,
    double cogsPercent,
    double marketingSpend,
    int forecastMonths,
    List<MonthRow> data,
    int? breakeven) {
  if (data.isEmpty) return [];
  final alerts = <_Alert>[];
  final last = data.last;

  if (churnRate > growthRate) {
    alerts.add(_Alert('churn-exceeds-growth', true, 'Churn Exceeds Growth',
        'Churn (${_n(churnRate)}%) is higher than monthly growth (${_n(growthRate)}%) — net MRR is shrinking each month.'));
  }
  if (breakeven == null) {
    alerts.add(_Alert('no-breakeven', false, 'Break-even Not Reached',
        'The business does not reach break-even within the $forecastMonths-month forecast window.'));
  }
  if (last.netProfit < 0) {
    alerts.add(_Alert(
        'negative-ebitda-final',
        true,
        'Negative EBITDA at Forecast End',
        'The business is still loss-making in Month $forecastMonths. Review your fixed cost structure.'));
  }
  if (cogsPercent > 50) {
    alerts.add(_Alert('high-cogs', true, 'Critical COGS Ratio',
        'COGS at ${_n(cogsPercent)}% of revenue leaves critically thin gross margins — operational efficiency is at risk.'));
  }
  if (data.any((r) => marketingSpend > r.revenue * (r.grossMargin / 100))) {
    alerts.add(const _Alert(
        'marketing-exceeds-gp',
        false,
        'Marketing Exceeds Gross Profit',
        'Monthly marketing spend exceeds gross profit in at least one month — customer acquisition cost is unsustainable.'));
  }
  if (growthRate > 15 && breakeven == null) {
    alerts.add(_Alert(
        'high-growth-no-breakeven',
        false,
        'High Growth Without Profitability',
        'Growth rate of ${_n(growthRate)}% is strong but break-even is not reached. Validate unit economics before presenting to investors.'));
  }
  return alerts;
}

class AnomalyAlerts extends StatefulWidget {
  const AnomalyAlerts({super.key});
  @override
  State<AnomalyAlerts> createState() => _AnomalyAlertsState();
}

class _AnomalyAlertsState extends State<AnomalyAlerts> {
  final Set<String> _dismissed = {};
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final s = context.watch<ProjectionStore>();
    final data = calcMonthlyData(s.inputs);
    final breakeven = calcBreakeven(s.inputs);
    final active = _detectAlerts(s.growthRate, s.churnRate, s.cogsPercent,
        s.marketingSpend, s.forecastMonths, data, breakeven);

    // A dismissal only lasts while its alert condition stays active.
    _dismissed.removeWhere((id) => !active.any((a) => a.id == id));

    final visible = active.where((a) => !_dismissed.contains(a.id)).toList();
    if (visible.isEmpty) return const SizedBox.shrink();

    final criticalCount = visible.where((a) => a.critical).length;
    final warningCount = visible.length - criticalCount;
    final dominant = criticalCount > 0 ? EW.cError : EW.cWarning;

    Widget badge(String text, Color c) => Container(
          margin: const EdgeInsets.only(right: 8),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: EW.o(c, 0.10),
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: EW.o(c, 0.25)),
          ),
          child: Text(text,
              style: EW.t(10.5,
                  weight: FontWeight.w700, color: c, letterSpacing: 0.3)),
        );

    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.only(top: 10),
      decoration:
          const BoxDecoration(border: Border(top: BorderSide(color: EW.hair))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => setState(() => _expanded = !_expanded),
              child: Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                runSpacing: 6,
                children: [
                  Text(_expanded ? '▲' : '▼',
                      style:
                          EW.t(11, weight: FontWeight.w700, color: dominant)),
                  const SizedBox(width: 8),
                  if (criticalCount > 0)
                    badge('$criticalCount critical', EW.cError),
                  if (warningCount > 0)
                    badge('$warningCount warning${warningCount > 1 ? 's' : ''}',
                        EW.cWarning),
                  Text(_expanded ? 'hide' : 'show alerts',
                      style: EW.t(10.5, color: EW.o(EW.fgMuted, 0.6))),
                ],
              ),
            ),
          ),
          if (_expanded)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final a in visible)
                    ConstrainedBox(
                      constraints:
                          const BoxConstraints(minWidth: 220, maxWidth: 420),
                      child: IntrinsicWidth(
                        child: Container(
                          padding: const EdgeInsets.fromLTRB(14, 9, 12, 9),
                          decoration: BoxDecoration(
                            color: EW.o(
                                a.critical ? EW.cError : EW.cWarning, 0.05),
                            borderRadius: BorderRadius.circular(6),
                            border: Border(
                              left: BorderSide(
                                  color: a.critical ? EW.cError : EW.cWarning,
                                  width: 3),
                              top: BorderSide(
                                  color: EW.o(
                                      a.critical ? EW.cError : EW.cWarning,
                                      0.16)),
                              right: BorderSide(
                                  color: EW.o(
                                      a.critical ? EW.cError : EW.cWarning,
                                      0.16)),
                              bottom: BorderSide(
                                  color: EW.o(
                                      a.critical ? EW.cError : EW.cWarning,
                                      0.16)),
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(a.title,
                                        style: EW.t(11.5,
                                            weight: FontWeight.w700,
                                            color: a.critical
                                                ? EW.cError
                                                : EW.cWarning)),
                                    const SizedBox(height: 2),
                                    Text(a.description,
                                        style: EW.t(11,
                                            color: EW.fgMuted, height: 1.6)),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 10),
                              Tooltip(
                                message: 'Dismiss for this session',
                                child: MouseRegion(
                                  cursor: SystemMouseCursors.click,
                                  child: GestureDetector(
                                    onTap: () =>
                                        setState(() => _dismissed.add(a.id)),
                                    child: Text('✕',
                                        style: EW.t(12,
                                            color: EW.o(EW.fgMuted, 0.4))),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
