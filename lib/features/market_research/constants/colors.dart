import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Canvas & Box Colors (Exact violet/plum from reference)
  static const Color background = Color(0xFF22163E);     // Left features canvas
  static const Color deepSurface = Color(0xFF281B4B);    // Right Ask Elly panel
  static const Color cardFill = Color(0xFF1E1438);       // Inset boxes
  static const Color cardFillHover = Color(0xFF2D1F52);

  // Borders & Dividers
  static const Color border = Color(0xFF382A5C);
  static const Color borderSubtle = Color(0xFF453570);

  // Accents & Buttons
  static const Color primary = Color(0xFFC7B8EA);
  static const Color primaryVariant = Color(0xFFA28FD4);
  static const Color buttonBg = Color(0xFFC7B8EA);
  static const Color buttonText = Color(0xFF221543);

  // Typography
  static const Color textWhite = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFFEDE8F5);
  static const Color textMuted = Color(0xFFA597C9);
  static const Color textSubtle = Color(0xFF736598);

  // Semantic States
  static const Color success = Color(0xFF6BE38F);
  static const Color warning = Color(0xFFF0A93B);
  static const Color error = Color(0xFFE24B4A);
  static const Color chartHist = Color(0xFF665487);
  static const Color chartGrid = Color(0xFF2D1F4F);

  // Task Status Pills
  static const Color statusTodo = Color(0xFFA597C9);
  static const Color statusDoing = Color(0xFFC7B8EA);
  static const Color statusDone = Color(0xFF6BE38F);
}
