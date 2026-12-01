import 'package:flutter/material.dart';
import 'Home_Page.dart';

final ThemeData ellyGeneratorTheme = ThemeData(
  brightness: Brightness.dark,
  scaffoldBackgroundColor: const Color(0xFF090414),
  colorScheme: const ColorScheme.dark(
    surface: Color(0xFF150C2A),
    primary: Color(0xFF9B51E0),
    secondary: Color(0xFFC084FC),
    onSurface: Colors.white,
    onPrimary: Colors.white,
  ),
  textTheme: const TextTheme(
    headlineMedium: TextStyle(
      color: Colors.white,
      fontWeight: FontWeight.bold,
      fontSize: 28,
    ),
    bodyMedium: TextStyle(
      color: Color(0xFF9A91A8),
      fontSize: 16,
    ),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: const Color(0xFF9B51E0),
      foregroundColor: Colors.white,
      elevation: 6,
      shadowColor: const Color(0xFF9B51E0).withValues(alpha: 0.5),
      shape: const StadiumBorder(),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      textStyle: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
      ),
    ),
  ),
);

class UniversalGeneratorEntry extends StatelessWidget {
  const UniversalGeneratorEntry({super.key});

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: ellyGeneratorTheme,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: Center(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 440),
              decoration: BoxDecoration(
                color: const Color(0xFF090414),
                border: Border.symmetric(
                  vertical: BorderSide(
                    color: Colors.white.withValues(alpha: 0.08),
                    width: 1,
                  ),
                ),
              ),
              child: ClipRect(
                child: LayoutBuilder(
                  builder: (ctx, constraints) {
                    final media = MediaQuery.of(ctx);
                    final activeWidth =
                        constraints.maxWidth < 440 ? constraints.maxWidth : 440.0;
                    return MediaQuery(
                      data: media.copyWith(
                        size: Size(activeWidth, media.size.height),
                      ),
                      child: Navigator(
                        onGenerateRoute: (_) => MaterialPageRoute(
                          builder: (_) => MyHomePage(
                            title: 'Universal Generator',
                            onReturn: () => Navigator.of(context).pop(),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
