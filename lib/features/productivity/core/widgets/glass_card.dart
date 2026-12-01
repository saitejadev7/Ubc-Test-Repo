import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final Color? borderColor;
  final Color? borderTopColor;
  final double borderTopWidth;
  final Color? borderLeftColor;
  final double borderLeftWidth;
  final Color? backgroundColor;
  final VoidCallback? onTap;

  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = 12.0,
    this.borderColor,
    this.borderTopColor,
    this.borderTopWidth = 0.0,
    this.borderLeftColor,
    this.borderLeftWidth = 0.0,
    this.backgroundColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final baseBorder = borderColor ?? AppColors.border;
    final topWidth = borderTopColor != null ? (borderTopWidth > 0 ? borderTopWidth : 3.0) : 0.0;
    final leftWidth = borderLeftColor != null ? (borderLeftWidth > 0 ? borderLeftWidth : 3.0) : 0.0;

    Widget cardContent = ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Container(
        decoration: BoxDecoration(
          color: backgroundColor ?? AppColors.cardFill,
          borderRadius: BorderRadius.circular(borderRadius),
          border: Border.all(color: baseBorder, width: 1.2), // 100% uniform border
        ),
        child: Stack(
          children: [
            // Safe Top Accent Stripe
            if (topWidth > 0 && borderTopColor != null)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: topWidth,
                child: Container(color: borderTopColor),
              ),

            // Safe Left Accent Stripe
            if (leftWidth > 0 && borderLeftColor != null)
              Positioned(
                top: 0,
                bottom: 0,
                left: 0,
                width: leftWidth,
                child: Container(color: borderLeftColor),
              ),

            // Content
            Padding(
              padding: padding,
              child: child,
            ),
          ],
        ),
      ),
    );

    if (onTap != null) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(borderRadius),
        child: cardContent,
      );
    }
    return cardContent;
  }
}