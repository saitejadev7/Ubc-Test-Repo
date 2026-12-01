import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/colors.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get darkTheme {
    final String? interFont = GoogleFonts.inter().fontFamily;

    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.background,
      primaryColor: AppColors.primary,
      fontFamily: interFont,
      textTheme: ThemeData.dark().textTheme.apply(
        fontFamily: interFont,
        bodyColor: AppColors.textPrimary,
        displayColor: AppColors.textWhite,
      ),
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primary,
        surface: AppColors.deepSurface,
        error: AppColors.error,
      ),
    );
  }
}
