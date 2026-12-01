import 'package:flutter/material.dart';
import '../core/theme.dart';

class BreakevenBar extends StatelessWidget {
  const BreakevenBar({super.key, required this.breakevenMonth, required this.forecastMonths});
  final int? breakevenMonth;
  final int forecastMonths;

  @override
  Widget build(BuildContext context) {
    final pct = breakevenMonth != null
        ? ((breakevenMonth! / forecastMonths) * 100).clamp(0, 100).toDouble()
        : 100.0;
    final label = breakevenMonth != null
        ? 'Estimated break-even: Month $breakevenMonth'
        : 'Not reached within forecast';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('CASH RUNWAY TO BREAK-EVEN',
            style: EW.t(11, weight: FontWeight.w500, color: EW.fgMuted, letterSpacing: 0.55)),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: Container(
            height: 6,
            color: EW.hair,
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: pct / 100,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                color: breakevenMonth != null ? EW.primary : EW.cError,
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(label, style: EW.t(11, color: EW.fgMuted)),
      ],
    );
  }
}
