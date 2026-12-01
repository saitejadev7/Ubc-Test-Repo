import 'package:flutter/material.dart';
import '../constants/colors.dart';

class SuggestedPrompts extends StatelessWidget {
  final ValueChanged<String> onSelectPrompt;

  const SuggestedPrompts({
    super.key,
    required this.onSelectPrompt,
  });

  static const List<String> prompts = [
    'Give me a market summary for the EV industry in Australia',
    'I want to manufacture and sell ceramic mugs, give me market leads',
    'Compare Google Trends for urban farming and hydroponics',
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 12),
          // Icon with sparkles
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.cardFillHover,
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.borderSubtle,
                width: 1,
              ),
            ),
            child: const Center(
              child: Icon(
                Icons.insights_rounded,
                size: 24,
                color: AppColors.primary,
              ),
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            "Hi, I'm Elly",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.textWhite,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Your market research assistant',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.5,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 20),
          // Suggested prompt cards
          ...prompts.map((prompt) {
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: AppColors.cardFill,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.border,
                  width: 1,
                ),
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => onSelectPrompt(prompt),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            prompt,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                              height: 1.35,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.chevron_right_rounded,
                          size: 18,
                          color: AppColors.primaryVariant,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
