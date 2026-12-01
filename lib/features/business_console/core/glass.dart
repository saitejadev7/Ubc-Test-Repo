import 'dart:ui';
import 'package:flutter/material.dart';
import 'theme.dart';

const _sheetBegin = Alignment(-0.34, -1);
const _sheetEnd = Alignment(0.34, 1);

/// `.glass` — dark tinted sheet + hairline rim + soft drop shadow.
/// (The CSS also blurs the backdrop, but the veil is ~85% opaque so the blur
/// is imperceptible on cards; it is omitted here to keep scrolling smooth.)
class Glass extends StatelessWidget {
  const Glass({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.radius = 28,
    this.width,
    this.height,
  });
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double radius;
  final double? width, height;

  @override
  Widget build(BuildContext context) => Container(
        width: width,
        height: height,
        margin: margin,
        padding: padding,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: _sheetBegin,
            end: _sheetEnd,
            colors: [Color(0xD6221838), Color(0xE0181128)],
          ),
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: EW.w(0.10)),
          boxShadow: const [
            BoxShadow(
                color: Color(0x73080412), blurRadius: 32, offset: Offset(0, 8)),
          ],
        ),
        child: child,
      );
}

/// `.glass-inset` — nested panel inside a Glass card.
BoxDecoration glassInset({double radius = 10}) => BoxDecoration(
      color: const Color(0x0EBEAAFF),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: EW.w(0.07)),
    );

/// `bg-white/[0.05] border-hair rounded-[10px]` — OutputPanel's BG panels.
BoxDecoration panelDecoration({double radius = 10}) => BoxDecoration(
      color: EW.surface1,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: EW.hair),
    );

/// `.glass-chrome` — blurred dark sheet used by sidebars and the top bar.
class GlassChrome extends StatelessWidget {
  const GlassChrome({super.key, required this.child, this.border});
  final Widget child;
  final Border? border;

  @override
  Widget build(BuildContext context) => ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: DecoratedBox(
            decoration:
                BoxDecoration(color: const Color(0x8C1A122C), border: border),
            child: child,
          ),
        ),
      );
}

/// `.glass-raised` — modals, dropdowns.
BoxDecoration glassRaised({double radius = 16}) => BoxDecoration(
      gradient: const LinearGradient(
        begin: _sheetBegin,
        end: _sheetEnd,
        colors: [Color(0xFF2A2044), Color(0xFF211A38)],
      ),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: EW.w(0.14)),
      boxShadow: const [
        BoxShadow(
            color: Color(0xA6040210), blurRadius: 64, offset: Offset(0, 24)),
      ],
    );

/// `.glass-tile` — lavender gradient icon square.
class GlassTile extends StatelessWidget {
  const GlassTile(
      {super.key, required this.child, this.size = 48, this.radius = 16});
  final Widget child;
  final double size, radius;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: _sheetBegin,
            end: _sheetEnd,
            colors: [Color(0xFFD6C3F8), Color(0xFFA98DDC)],
          ),
          borderRadius: BorderRadius.circular(radius),
          boxShadow: const [
            BoxShadow(
                color: Color(0x4D8C64DC), blurRadius: 18, offset: Offset(0, 6)),
          ],
        ),
        child: IconTheme(
          data: const IconThemeData(color: Color(0xFF2A1B47)),
          child: child,
        ),
      );
}

/// Page backdrops. `dashboard: true` adds the brighter overhead glow
/// (`.bloom-dashboard`); otherwise it is the flat `.bloom-app` base.
class Bloom extends StatelessWidget {
  const Bloom({super.key, this.dashboard = false, this.child});
  final bool dashboard;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final base = dashboard
        ? const [Color(0xFF3A2659), Color(0xFF281A41), Color(0xFF18132A)]
        : const [Color(0xFF34234F), Color(0xFF241839), Color(0xFF18132A)];
    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(0, -1),
              radius: 1.25,
              colors: base,
              stops: const [0, 0.45, 1],
            ),
          ),
        ),
        if (dashboard)
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0, -0.36),
                radius: 0.85,
                colors: [Color(0x2E8B69C8), Color(0x008B69C8)],
                stops: [0, 0.7],
              ),
            ),
          ),
        if (child != null) child!,
      ],
    );
  }
}

/// Hover-aware tappable — stands in for Tailwind's `hover:` variants.
class Hoverable extends StatefulWidget {
  const Hoverable({
    super.key,
    required this.builder,
    this.onTap,
    this.cursor,
    this.tooltip,
  });
  final Widget Function(BuildContext context, bool hovered) builder;
  final VoidCallback? onTap;
  final MouseCursor? cursor;
  final String? tooltip;

  @override
  State<Hoverable> createState() => _HoverableState();
}

class _HoverableState extends State<Hoverable> {
  bool _h = false;

  @override
  Widget build(BuildContext context) {
    Widget w = MouseRegion(
      cursor: widget.cursor ??
          (widget.onTap == null
              ? SystemMouseCursors.basic
              : SystemMouseCursors.click),
      onEnter: (_) => setState(() => _h = true),
      onExit: (_) => setState(() => _h = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: widget.builder(context, _h),
      ),
    );
    if (widget.tooltip != null) {
      w = Tooltip(message: widget.tooltip!, child: w);
    }
    return w;
  }
}

/// `.glass-pill` (and `.glass-pill-active` when [active]).
class GlassPill extends StatelessWidget {
  const GlassPill({
    super.key,
    required this.child,
    this.onTap,
    this.radius = 999,
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
    this.active = false,
    this.activeColor,
  });
  final Widget child;
  final VoidCallback? onTap;
  final double radius;
  final EdgeInsetsGeometry padding;
  final bool active;
  final Color? activeColor;

  @override
  Widget build(BuildContext context) => Hoverable(
        onTap: onTap,
        builder: (_, h) {
          final ac = activeColor ?? EW.primary;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: padding,
            decoration: BoxDecoration(
              color: active ? ac : (h ? EW.surface3 : EW.surface2),
              borderRadius: BorderRadius.circular(radius),
              border: Border.all(
                  color: active ? ac : EW.w(h ? 0.14 : 0.09)),
              boxShadow: active
                  ? [
                      BoxShadow(
                          color: EW.o(ac, 0.27),
                          blurRadius: 14,
                          offset: const Offset(0, 4))
                    ]
                  : null,
            ),
            child: child,
          );
        },
      );
}

/// Small spinner used inline across the app.
class Spinner extends StatelessWidget {
  const Spinner({super.key, this.size = 10, this.color});
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: size,
        height: size,
        child: CircularProgressIndicator(
            strokeWidth: 1.5, color: color ?? EW.fgFaint),
      );
}

/// `bg-primary text-primary-foreground` filled button.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    this.onTap,
    this.radius = 8,
    this.padding = const EdgeInsets.symmetric(vertical: 11, horizontal: 16),
    this.fontSize = 13,
    this.expand = true,
    this.glow = false,
  });
  final String label;
  final VoidCallback? onTap;
  final double radius, fontSize;
  final EdgeInsetsGeometry padding;
  final bool expand, glow;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Hoverable(
      onTap: onTap,
      cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.forbidden,
      builder: (_, h) => AnimatedOpacity(
        duration: const Duration(milliseconds: 150),
        opacity: enabled && h ? 0.85 : 1,
        child: Container(
          width: expand ? double.infinity : null,
          padding: padding,
          alignment: expand ? Alignment.center : null,
          decoration: BoxDecoration(
            color: enabled ? EW.primary : EW.w(0.07),
            borderRadius: BorderRadius.circular(radius),
            boxShadow: enabled && glow
                ? const [
                    BoxShadow(
                        color: Color(0x668C64DC),
                        blurRadius: 18,
                        offset: Offset(0, 4))
                  ]
                : null,
          ),
          child: Text(
            label,
            style: EW.t(fontSize,
                weight: FontWeight.w600,
                color: enabled ? EW.primaryFg : EW.fgFaint,
                letterSpacing: 0.4),
          ),
        ),
      ),
    );
  }
}
