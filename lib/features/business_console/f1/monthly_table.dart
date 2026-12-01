import 'package:flutter/material.dart';
import '../core/format.dart';
import '../core/theme.dart';
import 'projection_calc.dart';

class MonthlyTable extends StatelessWidget {
  const MonthlyTable({super.key, required this.data, required this.forecastMonths});
  final List<MonthRow> data;
  final int forecastMonths;

  @override
  Widget build(BuildContext context) {
    final visible = data.take(6).toList();
    final remaining = forecastMonths - 6;
    const headers = ['Month', 'Revenue', 'Expenses', 'Gross Margin', 'Net Profit'];

    Widget cell(String text, TextStyle style, {bool header = false}) => Expanded(
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 8, vertical: header ? 7 : 6),
            decoration: BoxDecoration(
              color: header ? EW.w(0.06) : null,
              border: Border(
                bottom: BorderSide(color: header ? EW.hair : EW.o(EW.hair, 0.5)),
              ),
            ),
            child: Text(text, style: style),
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 520),
            child: SizedBox(
              width: 520,
              child: Column(
                children: [
                  Row(children: [
                    for (final h in headers)
                      cell(h.toUpperCase(),
                          EW.t(10.5, weight: FontWeight.w600, color: EW.fgMuted, letterSpacing: 0.74),
                          header: true),
                  ]),
                  for (final r in visible)
                    _HoverRow(
                      child: Row(children: [
                        cell('M${r.month}', EW.t(12, color: EW.fgMuted)),
                        cell(formatCurrency(r.revenue), EW.t(12, weight: FontWeight.w500, color: EW.primary)),
                        cell(formatCurrency(r.expenses), EW.t(12, color: EW.cError)),
                        cell('${r.grossMargin.toStringAsFixed(1)}%', EW.t(12, color: EW.o(EW.fg, 0.7))),
                        cell(formatCurrency(r.netProfit),
                            EW.t(12, weight: FontWeight.w600,
                                color: r.netProfit >= 0 ? EW.cSuccess : EW.cError)),
                      ]),
                    ),
                ],
              ),
            ),
          ),
        ),
        if (forecastMonths > 6 && remaining > 0)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(border: Border(top: BorderSide(color: EW.o(EW.hair, 0.5)))),
            child: Text('… $remaining more months — export to see full table',
                textAlign: TextAlign.center,
                style: EW.t(11, color: EW.o(EW.fgMuted, 0.7))),
          ),
      ],
    );
  }
}

class _HoverRow extends StatefulWidget {
  const _HoverRow({required this.child});
  final Widget child;
  @override
  State<_HoverRow> createState() => _HoverRowState();
}

class _HoverRowState extends State<_HoverRow> {
  bool _h = false;
  @override
  Widget build(BuildContext context) => MouseRegion(
        onEnter: (_) => setState(() => _h = true),
        onExit: (_) => setState(() => _h = false),
        child: Container(color: _h ? EW.o(EW.primary, 0.05) : null, child: widget.child),
      );
}
