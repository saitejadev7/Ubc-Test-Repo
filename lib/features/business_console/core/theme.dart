import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Design tokens — 1:1 with `index.css` (@theme block) and `lib/colors.ts`.
class EW {
  EW._();

  // Base surfaces
  static const bgDeep = Color(0xFF18132A);
  static const bgRaise = Color(0xFF241839);
  static const bgTop = Color(0xFF3A2659);

  // Text ramp
  static const fg = Color(0xFFFFFFFF);
  static const fg2 = Color(0xFFCFC7E4);
  static const fgMuted = Color(0xFFA79FC2);
  static const fgFaint = Color(0xFF9B93B8);

  // Lavender accent
  static const primary = Color(0xFFCEB8F6);
  static const primaryFg = Color(0xFF241839);
  static const accent2 = Color(0xFFB79DE5);
  static const secondary = Color(0xFF3A2659);

  // Brand purple (filled surfaces carrying white text)
  static const brand = Color(0xFF7C4DD6);
  static const brandHi = Color(0xFF9473F6);
  static const brandDeep = Color(0xFF532E86);

  // Semantic
  static const success = Color(0xFF6BE38F);
  static const successFill = Color(0xFF4FC776);
  static const danger = Color(0xFFF27272);
  static const dangerFill = Color(0xFFCC4949);
  static const warning = Color(0xFFF0A93B);
  static const info = Color(0xFF7FB4F5);

  // lib/colors.ts
  static const cSuccess = success;
  static const cError = danger;
  static const cWarning = warning;
  static const cPrimary = primary;
  static const cViolet = brandHi;
  static const cHist = fgFaint;
  static const cAxis = fgMuted;
  static const cTooltipBg = Color(0xFF211A38);

  // Borders / veils (white or lavender at fixed alpha)
  static const hair = Color(0x1AFFFFFF); // rgba(255,255,255,.10)
  static const lift = Color(0x29FFFFFF); // .16
  static const borderIn = Color(0x0FFFFFFF); // .06
  static const grid = Color(0x12FFFFFF); // .07
  static const surface1 = Color(0x0EBEAAFF); // rgba(190,170,255,.055)
  static const surface2 = Color(0x17BEAAFF); // .09
  static const surface3 = Color(0x24BEAAFF); // .14

  /// `color/NN` Tailwind opacity helper.
  static Color o(Color c, double opacity) =>
      c.withAlpha((opacity.clamp(0.0, 1.0) * 255).round());

  /// White at opacity — `bg-white/[0.06]`.
  static Color w(double opacity) => o(Colors.white, opacity);

  static ThemeData theme() {
    final base = ThemeData(
      brightness: Brightness.dark,
      useMaterial3: true,
      scaffoldBackgroundColor: Colors.transparent,
      colorScheme: const ColorScheme.dark(
        primary: primary,
        onPrimary: primaryFg,
        secondary: secondary,
        onSecondary: primary,
        surface: bgRaise,
        onSurface: fg,
        error: danger,
      ),
      canvasColor: bgRaise,
      dividerColor: hair,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      hoverColor: Colors.transparent,
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: primary,
        selectionColor: o(primary, 0.28),
        selectionHandleColor: primary,
      ),
      scrollbarTheme: ScrollbarThemeData(
        thickness: WidgetStateProperty.all(6),
        radius: const Radius.circular(3),
        thumbColor: WidgetStateProperty.resolveWith(
            (s) => o(primary, s.contains(WidgetState.hovered) ? 0.42 : 0.22)),
        trackColor: WidgetStateProperty.all(w(0.03)),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: bgRaise,
        elevation: 12,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: hair),
        ),
      ),
    );
    return base.copyWith(
      textTheme: base.textTheme.apply(
        fontFamily: GoogleFonts.inter().fontFamily,
        bodyColor: fg,
        displayColor: fg,
      ),
    );
  }

  /// Inter text style helper so call sites stay as terse as the Tailwind classes.
  static TextStyle t(
    double size, {
    FontWeight weight = FontWeight.w400,
    Color color = fg,
    double? height,
    double? letterSpacing,
    TextDecoration? decoration,
  }) =>
      GoogleFonts.inter(
        fontSize: size,
        fontWeight: weight,
        color: color,
        height: height,
        letterSpacing: letterSpacing,
        decoration: decoration,
      );
}
