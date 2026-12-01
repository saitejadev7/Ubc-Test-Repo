import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Displays the final success or error result with download action.
///
/// Mirrors the `.result-card` from the original HTML.
class ResultCard extends StatelessWidget {
  final bool isSuccess;
  final String? downloadUrl;
  final String? errorMessage;
  final int selectedCount;
  final VoidCallback onReset;
  final VoidCallback? onDownload;

  const ResultCard({
    super.key,
    required this.isSuccess,
    this.downloadUrl,
    this.errorMessage,
    this.selectedCount = 0,
    required this.onReset,
    this.onDownload,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        border: Border.all(
          color: isSuccess ? AppColors.success : AppColors.error,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Icon
          Text(
            isSuccess ? '✅' : '❌',
            style: const TextStyle(fontSize: 48),
          ),
          const SizedBox(height: 12),

          // Title
          Text(
            isSuccess ? 'Report Generated Successfully!' : 'Generation Failed',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),

          // Subtitle
          if (isSuccess)
            Text(
              'Your Excel workbook with $selectedCount template(s) is ready.',
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            )
          else if (errorMessage != null)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.errorGlow,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Text('⚠ ',
                      style: TextStyle(fontSize: 14, color: AppColors.error)),
                  Expanded(
                    child: Text(
                      errorMessage!,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.error,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          const SizedBox(height: 20),

          // Download button
          if (isSuccess && onDownload != null)
            MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                onTap: onDownload,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                  decoration: BoxDecoration(
                    gradient: AppGradients.successGradient,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.successGlow,
                        blurRadius: 20,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('📥 ', style: TextStyle(fontSize: 16)),
                      Text(
                        'Download Excel Report',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

          const SizedBox(height: 16),

          // Reset button
          MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: onReset,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.border),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  '↻ Generate Another Report',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
