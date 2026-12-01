import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../core/theme/app_colors.dart';
import '../../widgets/primitives.dart';
import 'tabs/business_tab.dart';
import 'tabs/intelligence_tab.dart';
import 'tabs/workspace_tab.dart';

enum ConsoleTab { business, intelligence, workspace }

class BusinessConsoleScreen extends StatefulWidget {
  final ConsoleTab initialTab;
  final VoidCallback onBack;
  final int unreadNotifications;
  final VoidCallback onOpenNotifications;
  final bool isDark;
  final ValueChanged<PanelData> onShowPanel;

  const BusinessConsoleScreen({
    super.key,
    this.initialTab = ConsoleTab.business,
    required this.onBack,
    required this.unreadNotifications,
    required this.onOpenNotifications,
    this.isDark = true,
    required this.onShowPanel,
  });

  @override
  State<BusinessConsoleScreen> createState() => _BusinessConsoleScreenState();
}

class _BusinessConsoleScreenState extends State<BusinessConsoleScreen> {
  late ConsoleTab _currentTab;

  @override
  void initState() {
    super.initState();
    _currentTab = widget.initialTab;
  }

  String get _title {
    switch (_currentTab) {
      case ConsoleTab.business:
        return 'ELLY Business';
      case ConsoleTab.intelligence:
        return 'ELLY Intelligence';
      case ConsoleTab.workspace:
        return 'Workspace';
    }
  }

  String get _subtitle {
    switch (_currentTab) {
      case ConsoleTab.business:
        return 'Powered by ElectraWireless';
      case ConsoleTab.intelligence:
        return 'AI Business Brain';
      case ConsoleTab.workspace:
        return 'Business Ecosystem';
    }
  }

  IconData get _icon {
    switch (_currentTab) {
      case ConsoleTab.business:
        return LucideIcons.chartColumn;
      case ConsoleTab.intelligence:
        return LucideIcons.brain;
      case ConsoleTab.workspace:
        return LucideIcons.folderOpen;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = ThemeColors(widget.isDark);

    return SafeArea(
      child: Column(
        children: [
          // Top Bar with 'Back to ELLY'
          Container(
            height: 36,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: colors.border)),
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  AppColors.primary.withValues(alpha: widget.isDark ? 0.15 : 0.08),
                  Colors.transparent,
                ],
              ),
            ),
            child: Row(
              children: [
                GestureDetector(
                  onTap: widget.onBack,
                  child: Row(
                    children: const [
                      Icon(LucideIcons.chevronLeft, color: AppColors.primary, size: 15),
                      SizedBox(width: 3),
                      Text(
                        'Back to ELLY',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Text(
                  'USER BUSINESS CONSOLE',
                  style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.8,
                    color: colors.mutedForeground,
                  ),
                ),
              ],
            ),
          ),

          // Console Header (px-4 pb-2 pt-3)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    gradient: _currentTab == ConsoleTab.workspace
                        ? null
                        : AppColors.deepPurpleGradient,
                    color: _currentTab == ConsoleTab.workspace ? colors.surface : null,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Icon(
                      _icon,
                      color: _currentTab == ConsoleTab.workspace ? colors.foreground : Colors.white,
                      size: 20,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          height: 1.2,
                          color: colors.foreground,
                        ),
                      ),
                      Text(
                        _subtitle,
                        style: TextStyle(
                          fontSize: 12,
                          color: colors.mutedForeground,
                        ),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: widget.onOpenNotifications,
                  behavior: HitTestBehavior.opaque,
                  child: SizedBox(
                    width: 36,
                    height: 36,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Center(
                          child: Icon(LucideIcons.bell, color: colors.foreground, size: 20),
                        ),
                        if (widget.unreadNotifications > 0)
                          Positioned(
                            right: 2,
                            top: 2,
                            child: Container(
                              width: 16,
                              height: 16,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: colors.danger,
                              ),
                              child: Center(
                                child: Text(
                                  '${widget.unreadNotifications}',
                                  style: const TextStyle(
                                    fontSize: 9,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                // Avatar Image with border-2 border-foreground/80
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: colors.foreground.withValues(alpha: 0.8),
                      width: 2,
                    ),
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      'assets/images/avatar.png',
                      width: 36,
                      height: 36,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        color: AppColors.primary,
                        child: const Icon(LucideIcons.user, color: Colors.white, size: 18),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Tab Body
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: _buildActiveTab(),
              ),
            ),
          ),

          // Bottom Navigation Bar
          Container(
            decoration: BoxDecoration(
              color: colors.frame,
              border: Border(top: BorderSide(color: colors.border, width: 1)),
            ),
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                _buildNavItem(ConsoleTab.business, 'Business', LucideIcons.chartColumn, colors),
                _buildNavItem(ConsoleTab.intelligence, 'Intelligence', LucideIcons.brain, colors),
                _buildNavItem(ConsoleTab.workspace, 'Workspace', LucideIcons.folderOpen, colors),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveTab() {
    switch (_currentTab) {
      case ConsoleTab.business:
        return BusinessTab(
          key: const ValueKey('business'),
          isDark: widget.isDark,
          onShowPanel: widget.onShowPanel,
        );
      case ConsoleTab.intelligence:
        return IntelligenceTab(
          key: const ValueKey('intelligence'),
          isDark: widget.isDark,
          onShowPanel: widget.onShowPanel,
        );
      case ConsoleTab.workspace:
        return WorkspaceTab(
          key: const ValueKey('workspace'),
          isDark: widget.isDark,
          onShowPanel: widget.onShowPanel,
        );
    }
  }

  Widget _buildNavItem(ConsoleTab tab, String label, IconData icon, ThemeColors colors) {
    final isSelected = _currentTab == tab;

    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _currentTab = tab),
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: isSelected ? AppColors.deepPurpleGradient : null,
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.6),
                          blurRadius: 14,
                          spreadRadius: 1,
                        ),
                      ]
                    : null,
              ),
              child: Center(
                child: Icon(
                  icon,
                  color: isSelected ? Colors.white : colors.mutedForeground,
                  size: 15,
                ),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: isSelected ? colors.foreground : colors.mutedForeground,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
