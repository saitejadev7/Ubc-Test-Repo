import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/constants/elly_data.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../features/business_console/business_console_entry.dart';
import '../../../../features/market_research/market_research_entry.dart';
import '../../../../features/productivity/productivity_entry.dart';
import '../../../../features/universal_generator/universal_generator_entry.dart';
import '../../../../widgets/primitives.dart';

class WorkspaceTab extends StatefulWidget {
  final bool isDark;
  final ValueChanged<PanelData> onShowPanel;

  const WorkspaceTab({
    super.key,
    required this.isDark,
    required this.onShowPanel,
  });

  @override
  State<WorkspaceTab> createState() => _WorkspaceTabState();
}

class _WorkspaceTabState extends State<WorkspaceTab> {
  String _selectedView = 'files';

  Future<void> _handleModuleClick(WorkspaceModule m) async {
    if (m.feature != LocalFeature.none) {
      Widget? target;
      switch (m.feature) {
        case LocalFeature.financialCenter:
          target = const FinancialCenterEntry();
          break;
        case LocalFeature.personalFinance:
          target = const PersonalFinanceEntry();
          break;
        case LocalFeature.investments:
          target = const InvestmentsEntry();
          break;
        case LocalFeature.revenueTracking:
          target = const RevenueTrackingEntry();
          break;
        case LocalFeature.marketResearch:
          target = const MarketResearchEntry();
          break;
        case LocalFeature.productivity:
          target = const ProductivityEntry();
          break;
        case LocalFeature.universalGenerator:
          target = const UniversalGeneratorEntry();
          break;
        case LocalFeature.none:
          break;
      }
      if (target != null && mounted) {
        await Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => target!),
        );
        return;
      }
    }
    if (m.link.isNotEmpty) {
      final uri = Uri.parse(m.link);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.platformDefault);
        return;
      }
    }
    _openModulePanel(m);
  }

  void _openModulePanel(WorkspaceModule m) {
    final colors = ThemeColors(widget.isDark);

    widget.onShowPanel(
      PanelData(
        title: m.label,
        description: 'Workspace module',
        child: Column(
          children: m.detail.split(', ').map((feat) {
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colors.surface.withValues(alpha: widget.isDark ? 0.6 : 0.8),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: colors.border, width: 0.8),
              ),
              child: Row(
                children: [
                  IconTile(
                    icon: m.icon,
                    tone: m.tone,
                    isDark: widget.isDark,
                    size: 36,
                    iconSize: 18,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      feat,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: colors.foreground,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = ThemeColors(widget.isDark);
    final cardColor = colors.card.withValues(alpha: widget.isDark ? 0.90 : 0.96);

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: IntrinsicHeight(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. Business Profile Card (rounded-2xl bg-card/90 p-3, no border)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [Color(0xFFB39DFC), Color(0xFF8B5CF6)],
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Center(
                                child: Icon(LucideIcons.building2, color: Colors.white, size: 24),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'ElectraWireless LLC',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: colors.foreground,
                                    ),
                                  ),
                                  Text(
                                    'Business ID: EW-2025-001',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: colors.mutedForeground,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: AppColors.primary.withValues(alpha: 0.25),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: const Text(
                                      'Pro Plan',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.only(top: 10),
                          decoration: BoxDecoration(
                            border: Border(top: BorderSide(color: colors.border, width: 1)),
                          ),
                          child: IntrinsicHeight(
                            child: Row(
                              children: [
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: _buildProfileStat(
                                      'Health Score',
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            '92',
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              color: colors.foreground,
                                            ),
                                          ),
                                          Text(
                                            '/100 ',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: colors.mutedForeground,
                                            ),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                                            decoration: BoxDecoration(
                                              color: colors.success.withValues(alpha: 0.15),
                                              borderRadius: BorderRadius.circular(4),
                                            ),
                                            child: Text(
                                              'Excellent',
                                              style: TextStyle(
                                                fontSize: 9,
                                                fontWeight: FontWeight.bold,
                                                color: colors.success,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      colors,
                                    ),
                                  ),
                                ),
                                VerticalDivider(width: 1, thickness: 1, color: colors.border),
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 12),
                                    child: _buildProfileStat(
                                      'Industry',
                                      Text(
                                        'Technology',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: colors.foreground,
                                        ),
                                      ),
                                      colors,
                                    ),
                                  ),
                                ),
                                VerticalDivider(width: 1, thickness: 1, color: colors.border),
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 12),
                                    child: _buildProfileStat(
                                      'Members',
                                      Text(
                                        '12',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: colors.foreground,
                                        ),
                                      ),
                                      colors,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // 2. Workspace Modules (4x2 Grid using explicit Rows)
                  Text(
                    'Workspace Modules',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: colors.foreground,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _buildModuleRow(EllyData.workspaceModules.sublist(0, 4), colors, cardColor),
                  const SizedBox(height: 8),
                  _buildModuleRow(EllyData.workspaceModules.sublist(4, 8), colors, cardColor),
                  const SizedBox(height: 12),

                  // 3. Workspace Activity Section (Files / Projects / Integrations) stretched to footer
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SegmentedControl<String>(
                            value: _selectedView,
                            isDark: widget.isDark,
                            onChanged: (val) => setState(() => _selectedView = val),
                            options: const [
                              SegmentOption('files', 'Recent Files'),
                              SegmentOption('projects', 'Projects'),
                              SegmentOption('integrations', 'Integrations'),
                            ],
                          ),
                          const SizedBox(height: 8),
                          _buildActivityContent(colors),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildModuleRow(
    List<WorkspaceModule> modules,
    ThemeColors colors,
    Color cardColor,
  ) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: List.generate(modules.length, (i) {
          final m = modules[i];
          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(right: i < modules.length - 1 ? 8.0 : 0.0),
              child: GestureDetector(
                onTap: () => _handleModuleClick(m),
                behavior: HitTestBehavior.opaque,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconTile(
                        icon: m.icon,
                        tone: m.tone,
                        isDark: widget.isDark,
                        size: 36,
                        iconSize: 16,
                        borderRadius: 17,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        m.label,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          height: 1.2,
                          color: colors.foreground,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildProfileStat(String label, Widget valueWidget, ThemeColors colors) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: colors.mutedForeground,
          ),
        ),
        const SizedBox(height: 2),
        valueWidget,
      ],
    );
  }

  Widget _buildActivityContent(ThemeColors colors) {
    if (_selectedView == 'files') {
      return Padding(
        padding: const EdgeInsets.only(top: 2),
        child: Column(
          children: List.generate(EllyData.recentFiles.length, (i) {
            final f = EllyData.recentFiles[i];
            Color badgeColor;
            if (f.badge == 'W') {
              badgeColor = colors.info;
            } else if (f.badge == 'PDF') {
              badgeColor = colors.danger;
            } else {
              badgeColor = colors.warning;
            }

            return Padding(
              padding: EdgeInsets.only(bottom: i < EllyData.recentFiles.length - 1 ? 8.0 : 0.0),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: badgeColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text(
                        f.badge,
                        style: const TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          f.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: colors.foreground,
                          ),
                        ),
                        Text(
                          f.time,
                          style: TextStyle(
                            fontSize: 10,
                            color: colors.mutedForeground,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
        ),
      );
    } else if (_selectedView == 'projects') {
      return Padding(
        padding: const EdgeInsets.only(top: 2),
        child: Column(
          children: List.generate(EllyData.recentProjects.length, (i) {
            final p = EllyData.recentProjects[i];
            return Padding(
              padding: EdgeInsets.only(bottom: i < EllyData.recentProjects.length - 1 ? 10.0 : 0.0),
              child: Row(
                children: [
                  IconTile(
                    icon: p.icon,
                    tone: p.tone,
                    isDark: widget.isDark,
                    size: 32,
                    iconSize: 16,
                    borderRadius: 8,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              p.name,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: colors.foreground,
                              ),
                            ),
                            Text(
                              '${(p.progress * 100).round()}%',
                              style: TextStyle(
                                fontSize: 12,
                                color: colors.mutedForeground,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Container(
                          width: double.infinity,
                          height: 6,
                          decoration: BoxDecoration(
                            color: colors.surface,
                            borderRadius: BorderRadius.circular(3),
                          ),
                          child: FractionallySizedBox(
                            alignment: Alignment.centerLeft,
                            widthFactor: p.progress.clamp(0.0, 1.0),
                            child: Container(
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
        ),
      );
    } else {
      // Integrations (QuickBooks, Xero, Stripe, Google Drive)
      return Padding(
        padding: const EdgeInsets.only(top: 6, bottom: 2),
        child: Row(
          children: EllyData.integrations.map((integ) {
            Color? logoColor;
            Gradient? logoGradient;
            if (integ.short == 'qb') {
              logoColor = const Color(0xFF2CA01C);
            } else if (integ.short == 'xero') {
              logoColor = const Color(0xFF13B5EA);
            } else if (integ.short == 'S') {
              logoColor = const Color(0xFF635BFF);
            } else {
              logoGradient = const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFFBBC04), Color(0xFF34A853), Color(0xFF4285F4)],
              );
            }

            return Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: logoColor,
                      gradient: logoGradient,
                    ),
                    child: Center(
                      child: Text(
                        integ.short,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    integ.name,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: colors.foreground,
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(LucideIcons.check, color: colors.success, size: 10),
                      const SizedBox(width: 2),
                      Text(
                        'Connected',
                        style: TextStyle(
                          fontSize: 9,
                          color: colors.success,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      );
    }
  }
}
