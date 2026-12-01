import 'package:flutter/material.dart';

class ThinProgressBar extends StatelessWidget {
  final double percentage; // 0.0 to 100.0
  final Color barColor;
  final double height;

  const ThinProgressBar({
    super.key,
    required this.percentage,
    required this.barColor,
    this.height = 6.0,
  });

  @override
  Widget build(BuildContext context) {
    final clamped = (percentage / 100).clamp(0.0, 1.0);

    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(height / 2),
      ),
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: clamped,
        child: Container(
          decoration: BoxDecoration(
            color: barColor,
            borderRadius: BorderRadius.circular(height / 2),
          ),
        ),
      ),
    );
  }
}