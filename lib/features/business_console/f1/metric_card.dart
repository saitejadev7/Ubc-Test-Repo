import 'package:flutter/material.dart';
import '../core/glass.dart';
import '../core/theme.dart';

class MetricCard extends StatelessWidget {
  const MetricCard({super.key, required this.label, required this.value, this.subtext, this.valueColor});
  final String label, value;
  final String? subtext;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) => Glass(
        radius: 10,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label.toUpperCase(),
                style: EW.t(11, weight: FontWeight.w500, color: EW.fgMuted, letterSpacing: 0.66)),
            const SizedBox(height: 6),
            Text(value,
                style: EW.t(22, weight: FontWeight.w600, color: valueColor ?? EW.fg, height: 1.2)),
            if (subtext != null) ...[
              const SizedBox(height: 4),
              Text(subtext!, style: EW.t(11, color: EW.fgMuted)),
            ],
          ],
        ),
      );
}
