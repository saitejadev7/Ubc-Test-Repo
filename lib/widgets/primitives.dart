import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../core/theme/app_colors.dart';

class PanelData {
  final String title;
  final String? description;
  final Widget child;

  const PanelData({
    required this.title,
    this.description,
    required this.child,
  });
}

class AmbientDot {
  final double topFraction;
  final double leftFraction;
  final double delaySeconds;

  const AmbientDot({
    required this.topFraction,
    required this.leftFraction,
    required this.delaySeconds,
  });
}

class AmbientBackground extends StatefulWidget {
  final bool isDark;

  const AmbientBackground({super.key, this.isDark = true});

  @override
  State<AmbientBackground> createState() => _AmbientBackgroundState();
}

class _AmbientBackgroundState extends State<AmbientBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  static const List<AmbientDot> _dots = [
    AmbientDot(topFraction: 0.08, leftFraction: 0.86, delaySeconds: 0.0),
    AmbientDot(topFraction: 0.22, leftFraction: 0.09, delaySeconds: 1.2),
    AmbientDot(topFraction: 0.45, leftFraction: 0.60, delaySeconds: 2.4),
    AmbientDot(topFraction: 0.69, leftFraction: 0.82, delaySeconds: 0.6),
    AmbientDot(topFraction: 0.81, leftFraction: 0.21, delaySeconds: 1.8),
    AmbientDot(topFraction: 0.91, leftFraction: 0.06, delaySeconds: 3.0),
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 7),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;

    return IgnorePointer(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          final h = constraints.maxHeight;

          return Stack(
            children: [
              // 1. Top-Left Ambient Violet Glow
              Positioned(
                left: -96,
                top: -64,
                width: 320,
                height: 320,
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppColors.primary.withValues(alpha: isDark ? 0.26 : 0.16),
                        AppColors.primary.withValues(alpha: isDark ? 0.14 : 0.08),
                        AppColors.primary.withValues(alpha: isDark ? 0.04 : 0.02),
                        Colors.transparent,
                      ],
                      stops: const [0.0, 0.35, 0.65, 1.0],
                    ),
                  ),
                ),
              ),

              // 2. Center Top Ambient Aura
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: 300,
                child: Center(
                  child: Container(
                    width: 280,
                    height: 280,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          AppColors.primary.withValues(alpha: isDark ? 0.24 : 0.14),
                          AppColors.primary.withValues(alpha: isDark ? 0.12 : 0.06),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.45, 1.0],
                      ),
                    ),
                  ),
                ),
              ),

              // 3. Mid-Right Ambient Magenta Accent Glow
              Positioned(
                right: -80,
                top: h * 0.25,
                width: 288,
                height: 288,
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppColors.accent.withValues(alpha: isDark ? 0.22 : 0.14),
                        AppColors.accent.withValues(alpha: isDark ? 0.10 : 0.05),
                        Colors.transparent,
                      ],
                      stops: const [0.0, 0.40, 1.0],
                    ),
                  ),
                ),
              ),

              // 4. Bottom-Center Ambient Violet Glow
              Positioned(
                bottom: -96,
                left: (w - 384) / 2,
                width: 384,
                height: 384,
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppColors.primary.withValues(alpha: isDark ? 0.20 : 0.12),
                        AppColors.primary.withValues(alpha: isDark ? 0.08 : 0.04),
                        Colors.transparent,
                      ],
                      stops: const [0.0, 0.45, 1.0],
                    ),
                  ),
                ),
              ),

              // 5. Floating Ambient Dots
              AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  return Stack(
                    children: _dots.map((dot) {
                      final phase = ((_controller.value * 7.0 + dot.delaySeconds) % 7.0) / 7.0;
                      final t = 0.5 - 0.5 * math.cos(phase * 2 * math.pi);
                      final translateY = -14.0 * t;
                      final opacity = (0.35 + 0.45 * t).clamp(0.0, 1.0);

                      final x = dot.leftFraction * w;
                      final y = dot.topFraction * h + translateY;
                      final dotColor = isDark
                          ? Colors.white.withValues(alpha: opacity)
                          : AppColors.primary.withValues(alpha: opacity * 0.6);

                      return Positioned(
                        left: x,
                        top: y,
                        child: Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: dotColor,
                            boxShadow: [
                              BoxShadow(
                                color: dotColor.withValues(alpha: 0.4),
                                blurRadius: 4,
                                spreadRadius: 0.5,
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

class TowerOrb extends StatefulWidget {
  final double size;
  final double? iconSize;
  final bool isDark;

  const TowerOrb({
    super.key,
    this.size = 80,
    this.iconSize,
    this.isDark = true,
  });

  @override
  State<TowerOrb> createState() => _TowerOrbState();
}

class _TowerOrbState extends State<TowerOrb> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dimension = widget.size;
    final iconDimension = widget.iconSize ??
        (widget.size <= 64
            ? 28.0
            : (widget.size <= 80 ? 36.0 : 44.0));

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = 0.5 - 0.5 * math.cos(_controller.value * 2 * math.pi);
        final blurRadius = 40.0 + 30.0 * t;
        final spreadRadius = 6.0 + 8.0 * t;
        final opacity = 0.45 + 0.25 * t;

        return Container(
          width: dimension,
          height: dimension,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFA78BFA), Color(0xFF7C3AED)],
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF7C3AED).withValues(alpha: opacity),
                blurRadius: blurRadius,
                spreadRadius: spreadRadius,
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: dimension * 0.64,
                height: dimension * 0.64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.10),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.25),
                    width: 1.0,
                  ),
                ),
              ),
              Icon(
                LucideIcons.radioTower,
                color: Colors.white,
                size: iconDimension,
              ),
            ],
          ),
        );
      },
    );
  }
}

class SplashOrb extends StatefulWidget {
  final double size;

  const SplashOrb({super.key, this.size = 96});

  @override
  State<SplashOrb> createState() => _SplashOrbState();
}

class _SplashOrbState extends State<SplashOrb> with TickerProviderStateMixin {
  late AnimationController _glowController;
  late AnimationController _orbitController;

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();

    _orbitController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    )..repeat();
  }

  @override
  void dispose() {
    _glowController.dispose();
    _orbitController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size * 1.5,
      height: widget.size * 1.5,
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedBuilder(
            animation: _orbitController,
            builder: (context, child) {
              final scale = 0.85 + 0.50 * _orbitController.value;
              final opacity = (0.7 * (1.0 - _orbitController.value)).clamp(0.0, 0.7);

              return Transform.scale(
                scale: scale,
                child: Container(
                  width: widget.size,
                  height: widget.size,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: opacity),
                      width: 1.5,
                    ),
                  ),
                ),
              );
            },
          ),
          AnimatedBuilder(
            animation: _glowController,
            builder: (context, child) {
              final t = 0.5 - 0.5 * math.cos(_glowController.value * 2 * math.pi);
              final blurRadius = 40.0 + 30.0 * t;
              final spreadRadius = 6.0 + 8.0 * t;
              final opacity = 0.45 + 0.25 * t;

              return Container(
                width: widget.size,
                height: widget.size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.6),
                    width: 1,
                  ),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF6D28D9), Color(0xFF4F46E5)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF7C3AED).withValues(alpha: opacity),
                      blurRadius: blurRadius,
                      spreadRadius: spreadRadius,
                    ),
                  ],
                ),
                child: Center(
                  child: Container(
                    width: 12,
                    height: 12,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.white,
                          blurRadius: 16,
                          spreadRadius: 6,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class EllyLogo extends StatelessWidget {
  final double fontSize;
  final bool isDark;

  const EllyLogo({super.key, this.fontSize = 24, this.isDark = true});

  @override
  Widget build(BuildContext context) {
    final textColor = isDark ? Colors.white : AppColors.lightForeground;

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          height: 18,
          width: 18,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Container(
                height: 4,
                decoration: BoxDecoration(
                  color: textColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Container(
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 3),
        Text(
          'LLY',
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.5,
            color: textColor,
          ),
        ),
      ],
    );
  }
}

class ConsoleIconCluster extends StatelessWidget {
  final double size;
  final bool isDark;

  const ConsoleIconCluster({super.key, this.size = 32, this.isDark = true});

  @override
  Widget build(BuildContext context) {
    final colors = ThemeColors(isDark);
    final circleSize = size;
    final iconSize = size * 0.5;
    final overlap = circleSize * 0.1875; // -space-x-1.5 (6px on 32px)
    final step = circleSize - overlap;

    return SizedBox(
      height: circleSize,
      width: circleSize + step * 2,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            child: _buildCircle(LucideIcons.briefcaseBusiness, colors.primary, circleSize, iconSize, colors),
          ),
          Positioned(
            left: step,
            child: _buildCircle(LucideIcons.brain, colors.cyan, circleSize, iconSize, colors),
          ),
          Positioned(
            left: step * 2,
            child: _buildCircle(LucideIcons.folderOpen, colors.warning, circleSize, iconSize, colors),
          ),
        ],
      ),
    );
  }

  Widget _buildCircle(IconData icon, Color color, double d, double s, ThemeColors colors) {
    return Container(
      width: d,
      height: d,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: colors.card,
        border: Border.all(color: colors.border, width: 1),
      ),
      child: Center(
        child: Icon(icon, color: color, size: s),
      ),
    );
  }
}

class IconTile extends StatelessWidget {
  final IconData icon;
  final Tone tone;
  final double size;
  final double? iconSize;
  final double borderRadius;
  final bool isDark;

  const IconTile({
    super.key,
    required this.icon,
    required this.tone,
    this.size = 34,
    this.iconSize,
    this.borderRadius = 10,
    this.isDark = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: tone.backgroundColor(isDark),
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: Center(
        child: Icon(
          icon,
          color: tone.color(isDark),
          size: iconSize ?? size * 0.5,
        ),
      ),
    );
  }
}

class EllySwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool isDark;

  const EllySwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.isDark = true,
  });

  @override
  Widget build(BuildContext context) {
    final colors = ThemeColors(isDark);

    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 44,
        height: 24,
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: value ? AppColors.primary : colors.surface,
          boxShadow: value
              ? [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.6),
                    blurRadius: 14,
                  ),
                ]
              : null,
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 200),
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.2),
                  blurRadius: 3,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class SegmentOption<T> {
  final T value;
  final String label;

  const SegmentOption(this.value, this.label);
}

class SegmentItem<T> {
  final T value;
  final String label;

  const SegmentItem({required this.value, required this.label});
}

class SegmentedControl<T> extends StatelessWidget {
  final List<SegmentOption<T>> options;
  final T value;
  final ValueChanged<T> onChanged;
  final bool isDark;

  const SegmentedControl({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.isDark = true,
  });

  @override
  Widget build(BuildContext context) {
    final colors = ThemeColors(isDark);

    return Container(
      padding: const EdgeInsets.all(2.5),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: colors.border, width: 0.8),
      ),
      child: Row(
        children: options.map((opt) {
          final isSelected = opt.value == value;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(opt.value),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(vertical: 5),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text(
                    opt.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: isSelected ? Colors.white : colors.mutedForeground,
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

// In-Frame Panel (Drawer that slides up strictly within the 440px phone container)
class InFrameDrawer extends StatelessWidget {
  final PanelData data;
  final VoidCallback onClose;
  final bool isDark;

  const InFrameDrawer({
    super.key,
    required this.data,
    required this.onClose,
    this.isDark = true,
  });

  @override
  Widget build(BuildContext context) {
    final colors = ThemeColors(isDark);

    return Stack(
      children: [
        // Semi-transparent backdrop overlay inside container
        GestureDetector(
          onTap: onClose,
          child: Container(
            color: Colors.black.withValues(alpha: 0.55),
          ),
        ),

        // Sliding Drawer Card at bottom
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.78,
            ),
            padding: const EdgeInsets.fromLTRB(18, 10, 18, 20),
            decoration: BoxDecoration(
              color: colors.card,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
              border: Border(
                top: BorderSide(color: colors.border, width: 1.5),
                left: BorderSide(color: colors.border, width: 1),
                right: BorderSide(color: colors.border, width: 1),
              ),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black45,
                  blurRadius: 28,
                  offset: Offset(0, -4),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top drag handle
                Center(
                  child: Container(
                    width: 38,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: colors.mutedForeground.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),

                // Header
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            data.title,
                            style: TextStyle(
                              fontSize: 16.5,
                              fontWeight: FontWeight.bold,
                              color: colors.foreground,
                            ),
                          ),
                          if (data.description != null) ...[
                            const SizedBox(height: 2),
                            Text(
                              data.description!,
                              style: TextStyle(
                                fontSize: 11.5,
                                color: colors.mutedForeground,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: onClose,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: colors.surface,
                        ),
                        child: Icon(LucideIcons.x, color: colors.mutedForeground, size: 18),
                      ),
                    ),
                  ],
                ),
                Divider(color: colors.border, height: 18),

                // Content
                Flexible(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: data.child,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
