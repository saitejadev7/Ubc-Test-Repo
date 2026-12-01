import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// State for a single progress step.
enum StepStatus { pending, active, done, error }

/// Data for one step in the pipeline.
class ProgressStepData {
  final String id;
  final String label;
  final StepStatus status;

  const ProgressStepData({
    required this.id,
    required this.label,
    this.status = StepStatus.pending,
  });

  ProgressStepData copyWith({StepStatus? status}) {
    return ProgressStepData(id: id, label: label, status: status ?? this.status);
  }
}

/// Vertical progress stepper with animated indicators.
///
/// Mirrors the `.progress-steps` section from the original HTML.
class ProgressStepper extends StatelessWidget {
  final List<ProgressStepData> steps;

  const ProgressStepper({super.key, required this.steps});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: List.generate(steps.length, (i) {
        final step = steps[i];
        return _StepRow(index: i + 1, step: step);
      }),
    );
  }
}

class _StepRow extends StatelessWidget {
  final int index;
  final ProgressStepData step;

  const _StepRow({required this.index, required this.step});

  @override
  Widget build(BuildContext context) {
    Color textColor;
    Color indicatorBorderColor;
    Color? indicatorBgColor;
    Color indicatorTextColor;
    String indicatorText;
    List<BoxShadow>? glow;

    switch (step.status) {
      case StepStatus.pending:
        textColor = AppColors.textMuted;
        indicatorBorderColor = AppColors.border;
        indicatorBgColor = null;
        indicatorTextColor = AppColors.textMuted;
        indicatorText = '$index';
        break;
      case StepStatus.active:
        textColor = AppColors.accentLight;
        indicatorBorderColor = AppColors.accent;
        indicatorBgColor = null;
        indicatorTextColor = AppColors.accent;
        indicatorText = '$index';
        glow = [
          BoxShadow(color: AppColors.accentGlow, blurRadius: 12),
        ];
        break;
      case StepStatus.done:
        textColor = AppColors.success;
        indicatorBorderColor = AppColors.success;
        indicatorBgColor = AppColors.success;
        indicatorTextColor = Colors.white;
        indicatorText = '✓';
        glow = [
          BoxShadow(color: AppColors.successGlow, blurRadius: 12),
        ];
        break;
      case StepStatus.error:
        textColor = AppColors.error;
        indicatorBorderColor = AppColors.error;
        indicatorBgColor = AppColors.error;
        indicatorTextColor = Colors.white;
        indicatorText = '✕';
        break;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          // Circle indicator
          _AnimatedIndicator(
            status: step.status,
            borderColor: indicatorBorderColor,
            bgColor: indicatorBgColor,
            textColor: indicatorTextColor,
            text: indicatorText,
            glow: glow,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 300),
              style: TextStyle(
                fontSize: 14,
                color: textColor,
                fontFamily:
                    Theme.of(context).textTheme.bodyMedium?.fontFamily,
              ),
              child: Text(step.label),
            ),
          ),
        ],
      ),
    );
  }
}

/// Animated circle indicator that pulses when active.
class _AnimatedIndicator extends StatefulWidget {
  final StepStatus status;
  final Color borderColor;
  final Color? bgColor;
  final Color textColor;
  final String text;
  final List<BoxShadow>? glow;

  const _AnimatedIndicator({
    required this.status,
    required this.borderColor,
    this.bgColor,
    required this.textColor,
    required this.text,
    this.glow,
  });

  @override
  State<_AnimatedIndicator> createState() => _AnimatedIndicatorState();
}

class _AnimatedIndicatorState extends State<_AnimatedIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _pulseAnimation = Tween<double>(begin: 12, end: 24).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    if (widget.status == StepStatus.active) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant _AnimatedIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.status == StepStatus.active && !_controller.isAnimating) {
      _controller.repeat(reverse: true);
    } else if (widget.status != StepStatus.active && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.status == StepStatus.active) {
      return AnimatedBuilder(
        animation: _pulseAnimation,
        builder: (context, child) {
          return Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: widget.borderColor, width: 2),
              color: widget.bgColor,
              boxShadow: [
                BoxShadow(
                  color: AppColors.accentGlow,
                  blurRadius: _pulseAnimation.value,
                ),
              ],
            ),
            alignment: Alignment.center,
            child: Text(
              widget.text,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: widget.textColor,
              ),
            ),
          );
        },
      );
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: widget.borderColor, width: 2),
        color: widget.bgColor,
        boxShadow: widget.glow,
      ),
      alignment: Alignment.center,
      child: Text(
        widget.text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: widget.textColor,
        ),
      ),
    );
  }
}
