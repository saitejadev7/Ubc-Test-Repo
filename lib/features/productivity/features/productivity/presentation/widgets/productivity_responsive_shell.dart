import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/theme/app_colors.dart';

class ProductivityResponsiveShell extends StatelessWidget {
  final Widget header;
  final Widget body;
  final Widget chatWidget;

  const ProductivityResponsiveShell({
    super.key,
    required this.header,
    required this.body,
    required this.chatWidget,
  });

  void _openMobileChatSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: const BoxConstraints(maxWidth: 395),
      builder: (ctx) {
        return ScrollConfiguration(
          behavior: const ScrollBehavior().copyWith(scrollbars: false),
          child: DraggableScrollableSheet(
            initialChildSize: 0.85,
            minChildSize: 0.5,
            maxChildSize: 0.95,
            builder: (_, scrollController) {
              return Container(
                decoration: const BoxDecoration(
                  color: AppColors.deepSurface,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                  border: Border(top: BorderSide(color: AppColors.border, width: 1.5)),
                ),
                child: chatWidget,
              );
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Pitch black background for the surrounding sides
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Center(
          child: Container(
            constraints: const BoxConstraints(
              maxWidth: 395, // 9cm mobile width matching elly-ui-test
            ),
            decoration: BoxDecoration(
              color: AppColors.background,
              border: Border.symmetric(
                vertical: BorderSide(
                  color: Colors.white.withValues(alpha: 0.08),
                  width: 1,
                ),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.6),
                  blurRadius: 30,
                  spreadRadius: 10,
                ),
              ],
            ),
            child: Stack(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Top Bar Header
                    header,

                    // Scrollable Mobile Body
                    Expanded(child: body),
                  ],
                ),

                // Floating "Ask Elly" button anchored inside the mobile screen
                Positioned(
                  bottom: 24,
                  right: 20,
                  child: FloatingActionButton.extended(
                    onPressed: () => _openMobileChatSheet(context),
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.deepSurface,
                    elevation: 6,
                    icon: const Icon(LucideIcons.sparkles, size: 16),
                    label: const Text(
                      'Ask Elly',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}