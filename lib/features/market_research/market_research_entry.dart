import 'package:flutter/material.dart';
import 'constants/colors.dart';
import 'screens/market_research_screen.dart';
import 'theme/app_theme.dart';

class MarketResearchEntry extends StatelessWidget {
  const MarketResearchEntry({super.key});

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    const maxWidth = 440.0;
    final isWide = mediaQuery.size.width > maxWidth;
    final constrainedWidth = isWide ? maxWidth : mediaQuery.size.width;

    return Theme(
      data: AppTheme.darkTheme,
      child: ColoredBox(
        color: Colors.black,
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: maxWidth),
            width: double.infinity,
            height: double.infinity,
            decoration: isWide
                ? const BoxDecoration(
                    border: Border.symmetric(
                      vertical: BorderSide(color: AppColors.border, width: 1),
                    ),
                  )
                : null,
            child: ClipRect(
              child: MediaQuery(
                data: mediaQuery.copyWith(
                  size: Size(constrainedWidth, mediaQuery.size.height),
                ),
                child: MarketResearchScreen(
                  onGoBack: () => Navigator.of(context).pop(),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
