import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../core/theme/app_colors.dart';
import '../widgets/primitives.dart';

class PathwayScreen extends StatelessWidget {
  final VoidCallback onSelectUser;
  final bool isDark;

  const PathwayScreen({
    super.key,
    required this.onSelectUser,
    this.isDark = true,
  });

  @override
  Widget build(BuildContext context) {
    final colors = ThemeColors(isDark);

    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Column(
          children: [
            const SizedBox(height: 24),
            // Header Orb (Exact Next.js TowerOrb: 80px)
            TowerOrb(size: 80, isDark: isDark),
            const SizedBox(height: 18),
            Text(
              'ElectraWireless',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                letterSpacing: -0.5,
                color: colors.foreground,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Choose your intelligent pathway.',
              style: TextStyle(
                fontSize: 14,
                color: colors.mutedForeground,
              ),
            ),
            const SizedBox(height: 32),

            // Pathway Option 1: User (Active)
            GestureDetector(
              onTap: onSelectUser,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: isDark ? 0.16 : 0.12),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.75),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: isDark ? 0.28 : 0.15),
                      blurRadius: 28,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(LucideIcons.user, color: Colors.white, size: 24),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                'User',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                  color: colors.foreground,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Text(
                                  'ACTIVE',
                                  style: TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.8,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Business insights, operations & growth.',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: colors.mutedForeground,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 32,
                      height: 32,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.primary,
                      ),
                      child: const Icon(LucideIcons.check, color: Colors.white, size: 16),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Pathway Option 2: Industry (Coming Soon)
            _buildComingSoonCard(
              icon: LucideIcons.factory,
              title: 'Industry',
              subtitle: 'Analytics, operations & enterprise tools.',
              colors: colors,
            ),
            const SizedBox(height: 14),

            // Pathway Option 3: Government (Coming Soon)
            _buildComingSoonCard(
              icon: LucideIcons.landmark,
              title: 'Government',
              subtitle: 'Policy, monitoring & public intelligence.',
              colors: colors,
            ),

            const Spacer(),
            // Footer
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildFooterLink('Privacy', colors),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: Text('•', style: TextStyle(color: colors.mutedForeground)),
                ),
                _buildFooterLink('Terms', colors),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: Text('•', style: TextStyle(color: colors.mutedForeground)),
                ),
                _buildFooterLink('Help', colors),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    ),
    ),
    );
    },
    ),
    );
  }

  Widget _buildComingSoonCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required ThemeColors colors,
  }) {
    return Opacity(
      opacity: 0.55,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: colors.card.withValues(alpha: isDark ? 0.5 : 0.8),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: colors.border, width: 1),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colors.surface,
              ),
              child: Icon(icon, color: colors.mutedForeground, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: colors.foreground,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: colors.surface,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'COMING SOON',
                          style: TextStyle(
                            fontSize: 8.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.6,
                            color: colors.mutedForeground,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 11.5,
                      color: colors.mutedForeground,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFooterLink(String label, ThemeColors colors) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 12,
        color: colors.mutedForeground,
      ),
    );
  }
}
