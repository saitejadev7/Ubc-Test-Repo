import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/format.dart';
import '../core/theme.dart';
import 'anomaly_alerts.dart';
import 'projection_calc.dart';
import 'projection_store.dart';

const _scenarioLabels = {
  ScenarioPreset.bear: 'Bear',
  ScenarioPreset.base: 'Base',
  ScenarioPreset.bull: 'Bull',
  ScenarioPreset.custom: 'Custom',
};

const _scenarioColors = {
  ScenarioPreset.bear: EW.cError,
  ScenarioPreset.base: EW.primary,
  ScenarioPreset.bull: EW.cSuccess,
  ScenarioPreset.custom: EW.fgMuted,
};

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.label, required this.value, this.subtext});
  final String label;
  final Widget value;
  final Widget? subtext;

  @override
  Widget build(BuildContext context) => Container(
        constraints: const BoxConstraints(minWidth: 120),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment(-0.34, -1),
            end: Alignment(0.34, 1),
            colors: [Color(0xD6221838), Color(0xE0181128)],
          ),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: EW.w(0.10)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label.toUpperCase(),
                style: EW.t(10,
                    weight: FontWeight.w600,
                    color: EW.fgMuted,
                    letterSpacing: 0.8)),
            const SizedBox(height: 7),
            value,
            if (subtext != null) ...[const SizedBox(height: 4), subtext!],
          ],
        ),
      );
}

class FinancialSummaryBar extends StatelessWidget {
  const FinancialSummaryBar({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<ProjectionStore>();
    final data = calcMonthlyData(s.inputs);
    final breakeven = calcBreakeven(s.inputs);
    if (data.isEmpty) return const SizedBox.shrink();

    final finalMonth = data.last;
    final prev = data.length > 1 ? data[data.length - 2] : null;
    final totalRevenue = data.fold<double>(0, (a, r) => a + r.revenue);
    final revChangePct = (prev != null && prev.revenue > 0)
        ? ((finalMonth.revenue - prev.revenue) / prev.revenue) * 100
        : 0.0;
    final revUp = revChangePct >= 0;
    final totalGP =
        data.fold<double>(0, (a, r) => a + r.revenue * (r.grossMargin / 100));
    final avgGM =
        data.fold<double>(0, (a, r) => a + r.grossMargin) / data.length;

    final npColor = finalMonth.netProfit >= 0 ? EW.cSuccess : EW.cError;
    final beLabel =
        breakeven != null ? 'Month $breakeven' : '> ${s.forecastMonths} mo';
    final beColor = breakeven != null ? EW.primary : EW.cError;
    final runwayLabel =
        breakeven != null ? '$breakeven mo' : '> ${s.forecastMonths} mo';
    final runwayColor = breakeven != null ? EW.cSuccess : EW.cError;
    final sc = _scenarioColors[s.activeScenario]!;

    TextStyle big(Color c) =>
        EW.t(19, weight: FontWeight.w700, color: c, height: 1.2);
    TextStyle sub([Color c = EW.fgMuted]) => EW.t(10.5, color: c);

    final cards = <Widget>[
      _SummaryCard(
        label: 'Total Revenue',
        value: Text(formatCurrency(totalRevenue), style: big(EW.primary)),
        subtext: Text(
            '${revUp ? '▲' : '▼'} ${revChangePct.abs().toStringAsFixed(1)}% MoM (final)',
            style: sub(revUp ? EW.cSuccess : EW.cError)),
      ),
      _SummaryCard(
        label: 'Gross Profit',
        value: Text(formatCurrency(totalGP), style: big(EW.fg)),
        subtext: Text('${avgGM.toStringAsFixed(1)}% avg margin', style: sub()),
      ),
      _SummaryCard(
        label: 'Net Profit / Loss',
        value: Text(formatCurrency(finalMonth.netProfit), style: big(npColor)),
        subtext: Text(
            '${finalMonth.netProfit >= 0 ? 'Profitable' : 'Loss'} — Month ${s.forecastMonths}',
            style: sub(npColor)),
      ),
      _SummaryCard(
        label: 'Cash Runway',
        value: Text(runwayLabel, style: big(runwayColor)),
        subtext: Text(
            breakeven != null
                ? 'Break-even reached'
                : 'Not in forecast horizon',
            style: sub()),
      ),
      _SummaryCard(
        label: 'Break-even Point',
        value: Text(beLabel, style: big(beColor)),
        subtext: Text(
            breakeven != null
                ? 'Cumulative profit ≥ 0'
                : 'Outside forecast window',
            style: sub()),
      ),
      _SummaryCard(
        label: 'Scenario',
        value: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
          decoration: BoxDecoration(
            color: EW.o(sc, 0.12),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: EW.o(sc, 0.40)),
          ),
          child: Text(_scenarioLabels[s.activeScenario]!.toUpperCase(),
              style: EW.t(14,
                  weight: FontWeight.w700, color: sc, letterSpacing: 0.84)),
        ),
        subtext: Text('Active scenario', style: sub()),
      ),
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: const BoxDecoration(
        color: EW.surface1,
        border: Border(bottom: BorderSide(color: EW.hair)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, c) {
              if (c.maxWidth < 600) {
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final card in cards)
                        Padding(
                          padding: const EdgeInsets.only(right: 10),
                          child: SizedBox(width: 160, child: card),
                        ),
                    ],
                  ),
                );
              }
              // `flex gap-2.5 flex-wrap items-stretch` with `flex-1 min-w-[120px]`
              const gap = 10.0;
              const minW = 120.0;
              final perRow = ((c.maxWidth + gap) / (minW + gap))
                  .floor()
                  .clamp(1, cards.length);
              final rows = <Widget>[];
              for (var i = 0; i < cards.length; i += perRow) {
                final slice =
                    cards.sublist(i, (i + perRow).clamp(0, cards.length));
                rows.add(IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var k = 0; k < perRow; k++) ...[
                        if (k > 0) const SizedBox(width: gap),
                        Expanded(
                            child:
                                k < slice.length ? slice[k] : const SizedBox()),
                      ],
                    ],
                  ),
                ));
                if (i + perRow < cards.length) {
                  rows.add(const SizedBox(height: gap));
                }
              }
              return Column(children: rows);
            },
          ),
          const AnomalyAlerts(),
        ],
      ),
    );
  }
}
