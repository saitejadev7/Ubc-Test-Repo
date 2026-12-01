import 'package:flutter/material.dart';

/// Shared sizing rules for the compact, portrait page canvas.
class EllyPageSizing {
  const EllyPageSizing._();

  static double scaleForHeight(double viewportHeight) =>
      (viewportHeight / 1080).clamp(0.78, 1.0).toDouble();

  static double scale(BuildContext context, double value) =>
      value * scaleForHeight(MediaQuery.sizeOf(context).height);

  static double chartHeight(
    BuildContext context, {
    required double fraction,
    required double min,
    required double max,
  }) =>
      (MediaQuery.sizeOf(context).height * fraction)
          .clamp(min, max)
          .toDouble();
}
