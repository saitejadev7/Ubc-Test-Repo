import 'package:flutter/material.dart';

class KeyboardSafeDialog extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  final double maxHeight;

  const KeyboardSafeDialog({
    super.key,
    required this.child,
    this.maxWidth = 370,
    this.maxHeight = 640,
  });

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return AnimatedPadding(
      padding: EdgeInsets.only(bottom: bottomInset),
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: maxWidth,
          maxHeight: maxHeight,
        ),
        child: SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: child,
        ),
      ),
    );
  }
}