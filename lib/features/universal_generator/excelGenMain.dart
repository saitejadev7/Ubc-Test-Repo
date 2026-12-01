import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'theme/app_theme.dart';

/// Root widget for the PDF → Excel Generator Flutter app.
class ExcelGenApp extends StatelessWidget {
  const ExcelGenApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: AppTheme.darkTheme,
      child: const HomeScreen(),
    );
  }
}
