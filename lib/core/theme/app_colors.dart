import 'package:flutter/material.dart';

class AppColors {
  // Dark Theme (Default)
  static const Color darkBackground = Color(0xFF0F0A1F);
  static const Color darkFrame = Color(0xFF120A26);
  static const Color darkCard = Color(0xFF1A1132);
  static const Color darkSurface = Color(0xFF221840);
  static const Color darkForeground = Color(0xFFFFFFFF);
  static const Color darkMutedForeground = Color(0xFFA8A1C6);
  static const Color darkBorder = Color(0x388B5CF6); // rgb(139 92 246 / 0.22)

  // Light Theme
  static const Color lightBackground = Color(0xFFEDE7FF);
  static const Color lightFrame = Color(0xFFF6F3FF);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightSurface = Color(0xFFEDE7FF);
  static const Color lightForeground = Color(0xFF1B1235);
  static const Color lightMutedForeground = Color(0xFF645D82);
  static const Color lightBorder = Color(0x478B5CF6); // rgb(139 92 246 / 0.28)

  // Accents and Brand Colors
  static const Color primary = Color(0xFF8B5CF6);
  static const Color primaryLight = Color(0xFFA78BFA);
  static const Color primaryDark = Color(0xFF7C3AED);
  static const Color primaryDeep = Color(0xFF6D28D9);
  static const Color accent = Color(0xFFC13EE0);

  // Status Tones
  static const Color success = Color(0xFF22C55E);
  static const Color warning = Color(0xFFF59E0B);
  static const Color danger = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);
  static const Color cyan = Color(0xFF22D3EE);
  static const Color pink = Color(0xFFC13EE0);

  // Light Status Tones
  static const Color lightSuccess = Color(0xFF16A34A);
  static const Color lightWarning = Color(0xFFD97706);
  static const Color lightDanger = Color(0xFFDC2626);
  static const Color lightInfo = Color(0xFF2563EB);
  static const Color lightCyan = Color(0xFF0891B2);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [primaryLight, primaryDark],
  );

  static const LinearGradient deepPurpleGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF9F67FF), primaryDeep],
  );

  static const LinearGradient buttonAccentGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [Color(0xFFA855F7), accent],
  );

  static const LinearGradient userBubbleGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF9F67FF), Color(0xFF7C3AED)],
  );
}

class ThemeColors {
  final bool isDark;

  const ThemeColors(this.isDark);

  Color get background => isDark ? AppColors.darkBackground : AppColors.lightBackground;
  Color get frame => isDark ? AppColors.darkFrame : AppColors.lightFrame;
  Color get card => isDark ? AppColors.darkCard : AppColors.lightCard;
  Color get surface => isDark ? AppColors.darkSurface : AppColors.lightSurface;
  Color get foreground => isDark ? AppColors.darkForeground : AppColors.lightForeground;
  Color get mutedForeground => isDark ? AppColors.darkMutedForeground : AppColors.lightMutedForeground;
  Color get border => isDark ? AppColors.darkBorder : AppColors.lightBorder;
  Color get primary => AppColors.primary;
  Color get accent => AppColors.accent;
  Color get success => isDark ? AppColors.success : AppColors.lightSuccess;
  Color get warning => isDark ? AppColors.warning : AppColors.lightWarning;
  Color get danger => isDark ? AppColors.danger : AppColors.lightDanger;
  Color get info => isDark ? AppColors.info : AppColors.lightInfo;
  Color get cyan => isDark ? AppColors.cyan : AppColors.lightCyan;
}

enum Tone { violet, green, amber, red, blue, cyan, pink }

extension ToneExtension on Tone {
  Color color(bool isDark) {
    switch (this) {
      case Tone.violet:
        return AppColors.primary;
      case Tone.green:
        return isDark ? AppColors.success : AppColors.lightSuccess;
      case Tone.amber:
        return isDark ? AppColors.warning : AppColors.lightWarning;
      case Tone.red:
        return isDark ? AppColors.danger : AppColors.lightDanger;
      case Tone.blue:
        return isDark ? AppColors.info : AppColors.lightInfo;
      case Tone.cyan:
        return isDark ? AppColors.cyan : AppColors.lightCyan;
      case Tone.pink:
        return AppColors.pink;
    }
  }

  Color backgroundColor(bool isDark) => color(isDark).withValues(alpha: isDark ? 0.15 : 0.12);
}
