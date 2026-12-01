import 'package:flutter/material.dart';
import '../constants/colors.dart';
import 'go_back_button.dart';

class ChatHeader extends StatelessWidget {
  final bool webSearch;
  final ValueChanged<bool> onToggleWebSearch;
  final VoidCallback? onGoBack;

  const ChatHeader({
    super.key,
    required this.webSearch,
    required this.onToggleWebSearch,
    this.onGoBack,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        left: 16,
        right: 16,
        top: 8,
        bottom: 4,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Elly Market Research Assistant',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.textWhite,
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 3),
          const Text(
            "Hello, I'm Elly! Ask me anything about the market :)",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              SizedBox(
                height: 24,
                width: 38,
                child: FittedBox(
                  fit: BoxFit.contain,
                  child: Switch(
                    value: webSearch,
                    onChanged: onToggleWebSearch,
                    thumbColor: WidgetStateProperty.resolveWith<Color>((states) {
                      if (states.contains(WidgetState.selected)) {
                        return AppColors.buttonText;
                      }
                      return AppColors.textMuted;
                    }),
                    trackColor: WidgetStateProperty.resolveWith<Color>((states) {
                      if (states.contains(WidgetState.selected)) {
                        return AppColors.primary;
                      }
                      return AppColors.cardFill;
                    }),
                    trackOutlineColor: const WidgetStatePropertyAll<Color>(AppColors.border),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'Web Search',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              GoBackButton(onPressed: onGoBack),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
            margin: const EdgeInsets.only(bottom: 6),
            decoration: BoxDecoration(
              color: AppColors.cardFill,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: AppColors.borderSubtle,
                width: 1,
              ),
            ),
            child: Text(
              webSearch
                  ? 'Web search enabled; using live data from the web'
                  : 'Web search disabled',
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 11.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
