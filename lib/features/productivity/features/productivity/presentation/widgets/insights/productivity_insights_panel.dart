// import 'package:flutter/material.dart';
// import 'package:lucide_icons_flutter/lucide_icons.dart';
// import '../../../../../core/theme/app_colors.dart';
// import '../../../../../core/widgets/glass_card.dart';

// class ProductivityInsightsPanel extends StatelessWidget {
//   final String? insight;
//   final bool isLoading;
//   final String? error;
//   final VoidCallback onRefresh;

//   const ProductivityInsightsPanel({
//     super.key,
//     required this.insight,
//     required this.isLoading,
//     this.error,
//     required this.onRefresh,
//   });

//   List<String> _parseBullets(String text) {
//     return text
//         .split('\n')
//         .map((l) => l.trim())
//         .where((l) => l.isNotEmpty && (l.startsWith('-') || l.startsWith('•')))
//         .map((l) => l.replaceAll(RegExp(r'^[-•]\s*'), ''))
//         .toList();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final bullets = insight != null ? _parseBullets(insight!) : <String>[];

//     return GlassCard(
//       padding: const EdgeInsets.all(18),
//       borderColor: AppColors.primary.withOpacity(0.25),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               Container(
//                 width: 26,
//                 height: 26,
//                 decoration: const BoxDecoration(
//                   shape: BoxShape.circle,
//                   gradient: LinearGradient(
//                     colors: [AppColors.primary, AppColors.primaryVariant],
//                   ),
//                 ),
//                 child: const Center(
//                   child: Icon(LucideIcons.sparkles, size: 12, color: Colors.white),
//                 ),
//               ),
//               const SizedBox(width: 9),
//               const Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       'AI Productivity Insight',
//                       style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.primary),
//                     ),
//                     Text(
//                       'Generated from your stats and work profile',
//                       style: TextStyle(fontSize: 11, color: AppColors.textMuted),
//                     ),
//                   ],
//                 ),
//               ),
//               OutlinedButton.icon(
//                 onPressed: isLoading ? null : onRefresh,
//                 style: OutlinedButton.styleFrom(
//                   side: const BorderSide(color: AppColors.border, width: 1.5),
//                   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)),
//                   padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
//                   foregroundColor: AppColors.primary,
//                 ),
//                 icon: isLoading
//                     ? const SizedBox(
//                         width: 11,
//                         height: 11,
//                         child: CircularProgressIndicator(strokeWidth: 1.5, color: AppColors.primary),
//                       )
//                     : const Icon(LucideIcons.refreshCw, size: 11),
//                 label: Text(isLoading ? 'Thinking…' : 'Refresh', style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600)),
//               ),
//             ],
//           ),
//           const SizedBox(height: 14),

//           if (error != null)
//             Text(error!, style: const TextStyle(color: AppColors.error, fontSize: 12.5))
//           else if (isLoading && insight == null)
//             const Row(
//               children: [
//                 SizedBox(
//                   width: 13,
//                   height: 13,
//                   child: CircularProgressIndicator(strokeWidth: 1.5, color: AppColors.primary),
//                 ),
//                 SizedBox(width: 8),
//                 Text('Analysing your week…', style: TextStyle(color: AppColors.textMuted, fontSize: 12.5)),
//               ],
//             )
//           else if (bullets.isNotEmpty)
//             Column(
//               children: bullets.map((line) {
//                 return Padding(
//                   padding: const EdgeInsets.symmetric(vertical: 4.0),
//                   child: Row(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       const Text('• ', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 14)),
//                       Expanded(
//                         child: Text(
//                           line,
//                           style: const TextStyle(fontSize: 13, color: AppColors.textPrimary, height: 1.55),
//                         ),
//                       ),
//                     ],
//                   ),
//                 );
//               }).toList(),
//             )
//           else if (insight != null)
//             Text(
//               insight!,
//               style: const TextStyle(fontSize: 13, color: AppColors.textPrimary, height: 1.6),
//             )
//           else
//             const Text(
//               'Complete a few tasks and refresh to get your first insight.',
//               style: TextStyle(color: AppColors.textSubtle, fontSize: 12.5),
//             ),
//         ],
//       ),
//     );
//   }
// }


// same ui on mobile screen and pc screen version
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/widgets/glass_card.dart';

class ProductivityInsightsPanel extends StatelessWidget {
  final String? insight;
  final bool isLoading;
  final String? error;
  final VoidCallback onRefresh;

  const ProductivityInsightsPanel({
    super.key,
    required this.insight,
    required this.isLoading,
    this.error,
    required this.onRefresh,
  });

  List<String> _parseBullets(String text) {
    return text
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty && (l.startsWith('-') || l.startsWith('•')))
        .map((l) => l.replaceAll(RegExp(r'^[-•]\s*'), ''))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final bullets = insight != null ? _parseBullets(insight!) : <String>[];

    return GlassCard(
      padding: const EdgeInsets.all(12),
      borderColor: AppColors.primary.withValues(alpha: 0.25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 22,
                height: 22,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [AppColors.primary, AppColors.primaryVariant],
                  ),
                ),
                child: const Center(
                  child: Icon(LucideIcons.sparkles, size: 10, color: Colors.white),
                ),
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'AI Productivity Insight',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primary),
                    ),
                    Text(
                      'Generated from your weekly activity',
                      style: TextStyle(fontSize: 10, color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
              OutlinedButton.icon(
                onPressed: isLoading ? null : onRefresh,
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.border, width: 1.0),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  foregroundColor: AppColors.primary,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                icon: isLoading
                    ? const SizedBox(
                        width: 9,
                        height: 9,
                        child: CircularProgressIndicator(strokeWidth: 1.2, color: AppColors.primary),
                      )
                    : const Icon(LucideIcons.refreshCw, size: 10),
                label: Text(isLoading ? 'Wait…' : 'Refresh', style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          const SizedBox(height: 8),

          if (error != null)
            Text(error!, style: const TextStyle(color: AppColors.error, fontSize: 11))
          else if (isLoading && insight == null)
            const Row(
              children: [
                SizedBox(
                  width: 11,
                  height: 11,
                  child: CircularProgressIndicator(strokeWidth: 1.2, color: AppColors.primary),
                ),
                SizedBox(width: 6),
                Text('Analysing your week…', style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
              ],
            )
          else if (bullets.isNotEmpty)
            Column(
              children: bullets.take(3).map((line) { // Limits to top 3 insights to prevent vertical bloating
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('• ', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 12)),
                      Expanded(
                        child: Text(
                          line,
                          style: const TextStyle(fontSize: 11.5, color: AppColors.textPrimary, height: 1.35),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            )
          else if (insight != null)
            Text(
              insight!,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11.5, color: AppColors.textPrimary, height: 1.4),
            )
          else
            const Text(
              'Complete a few tasks and refresh to get your first insight.',
              style: TextStyle(color: AppColors.textSubtle, fontSize: 11),
            ),
        ],
      ),
    );
  }
}