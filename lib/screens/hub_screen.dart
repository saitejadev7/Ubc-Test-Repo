import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/constants/elly_data.dart';
import '../core/theme/app_colors.dart';
import '../widgets/primitives.dart';

class HubScreen extends StatefulWidget {
  final String userName;
  final bool darkMode;
  final ValueChanged<bool> onToggleDark;
  final VoidCallback onBack;
  final VoidCallback onOpenConsole;
  final VoidCallback onOpenNotifications;
  final ValueChanged<PanelData> onShowPanel;
  final VoidCallback onSignOut;

  const HubScreen({
    super.key,
    required this.userName,
    required this.darkMode,
    required this.onToggleDark,
    required this.onBack,
    required this.onOpenConsole,
    required this.onOpenNotifications,
    required this.onShowPanel,
    required this.onSignOut,
  });

  @override
  State<HubScreen> createState() => _HubScreenState();
}

class _HubScreenState extends State<HubScreen> {
  bool _systemOpen = true;
  late List<AIPermissionItem> _permissions;
  bool _memoryActive = true;

  @override
  void initState() {
    super.initState();
    _permissions = EllyData.createInitialPermissions();
  }

  int get _activePermissionsCount => _permissions.where((p) => p.enabled).length;

  void _openPermissionsPanel() {
    final colors = ThemeColors(widget.darkMode);

    widget.onShowPanel(
      PanelData(
        title: 'AI Permissions',
        description: '$_activePermissionsCount of ${_permissions.length} permissions active',
        child: StatefulBuilder(
          builder: (ctx, setPanelState) {
            return Column(
              children: _permissions.map((p) {
                return Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    border: Border(bottom: BorderSide(color: colors.border, width: 0.8)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              p.label,
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: colors.foreground,
                              ),
                            ),
                            const SizedBox(height: 1),
                            Text(
                              p.detail,
                              style: TextStyle(
                                fontSize: 11.5,
                                color: colors.mutedForeground,
                              ),
                            ),
                          ],
                        ),
                      ),
                      EllySwitch(
                        value: p.enabled,
                        isDark: widget.darkMode,
                        onChanged: (val) {
                          setPanelState(() {
                            p.enabled = val;
                            if (p.id == 'memory') _memoryActive = val;
                          });
                          setState(() {});
                        },
                      ),
                    ],
                  ),
                );
              }).toList(),
            );
          },
        ),
      ),
    );
  }

  void _openLogsPanel() {
    final colors = ThemeColors(widget.darkMode);

    widget.onShowPanel(
      PanelData(
        title: 'AI Logs & Transparency',
        description: 'Latest of 16 log entries',
        child: Column(
          children: EllyData.aiLogs.map((log) {
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colors.surface.withValues(alpha: 0.65),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: colors.border, width: 0.8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        log.action,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: colors.foreground,
                        ),
                      ),
                      Text(
                        log.time,
                        style: TextStyle(
                          fontSize: 10.5,
                          color: colors.mutedForeground,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Why: ${log.reason}',
                    style: TextStyle(
                      fontSize: 11,
                      color: colors.mutedForeground,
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

  void _openProfilePanel() {
    widget.onShowPanel(
      PanelData(
        title: widget.userName,
        description: 'ELLY ID . 100010001',
        child: GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 1.8,
          children: [
            _ProfileBox(label: 'Plan', value: 'Pro Plan', isDark: widget.darkMode),
            _ProfileBox(label: 'Pathway', value: 'User', isDark: widget.darkMode),
            _ProfileBox(label: 'Business', value: 'ElectraWireless LLC', isDark: widget.darkMode),
            _ProfileBox(label: 'Member since', value: '2025', isDark: widget.darkMode),
          ],
        ),
      ),
    );
  }

  void _openSosPanel() {
    final colors = ThemeColors(widget.darkMode);

    widget.onShowPanel(
      PanelData(
        title: 'SOS & Emergency',
        description: 'Get help immediately',
        child: Column(
          children: [
            const SizedBox(height: 8),
            GestureDetector(
              onTap: () async {
                final uri = Uri.parse('tel:911');
                if (await canLaunchUrl(uri)) {
                  await launchUrl(uri);
                }
              },
              child: Container(
                height: 48,
                decoration: BoxDecoration(
                  color: colors.danger,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(LucideIcons.phone, color: Colors.white, size: 18),
                    SizedBox(width: 8),
                    Text(
                      'Call emergency services',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Elly will share your ELLY ID with your emergency contacts.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: colors.mutedForeground,
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = ThemeColors(widget.darkMode);
    final cardColor = colors.card.withValues(alpha: widget.darkMode ? 0.80 : 0.90);

    return Container(
      color: colors.frame.withValues(alpha: 0.60),
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final h = constraints.maxHeight;
            final isTight = h < 740;
            final gap = isTight ? 8.0 : 12.0;
            final topPad = isTight ? 14.0 : 24.0;
            final botPad = isTight ? 10.0 : 16.0;

            return SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(20, topPad, 20, botPad),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                  // Top Hub Header
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Text(
                                  'ELLY ',
                                  style: TextStyle(
                                    fontSize: 30,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: -0.6,
                                    height: 1.15,
                                    color: AppColors.primary,
                                  ),
                                ),
                                Text(
                                  'HUB',
                                  style: TextStyle(
                                    fontSize: 30,
                                    fontWeight: FontWeight.w400,
                                    letterSpacing: -0.6,
                                    height: 1.15,
                                    color: colors.foreground,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Control. Personalize. Protect.',
                              style: TextStyle(
                                fontSize: 14,
                                color: colors.mutedForeground,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Row(
                          children: [
                            EllySwitch(
                              value: widget.darkMode,
                              isDark: widget.darkMode,
                              onChanged: widget.onToggleDark,
                            ),
                            const SizedBox(width: 12),
                            GestureDetector(
                              onTap: widget.onOpenNotifications,
                              behavior: HitTestBehavior.opaque,
                              child: SizedBox(
                                width: 36,
                                height: 36,
                                child: Stack(
                                  children: [
                                    Center(
                                      child: Icon(
                                        LucideIcons.bell,
                                        color: colors.foreground,
                                        size: 20,
                                      ),
                                    ),
                                    Positioned(
                                      right: 6,
                                      top: 6,
                                      child: Container(
                                        width: 8,
                                        height: 8,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: colors.foreground,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            GestureDetector(
                              onTap: widget.onBack,
                              child: Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: colors.surface,
                                ),
                                child: Center(
                                  child: Icon(
                                    LucideIcons.chevronRight,
                                    color: colors.foreground,
                                    size: 16,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: gap),

                  // User Profile Box
                  GestureDetector(
                    onTap: _openProfilePanel,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: colors.border, width: 1),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: AppColors.deepPurpleGradient,
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primary.withValues(alpha: 0.5),
                                  blurRadius: 16,
                                ),
                              ],
                            ),
                            child: Center(
                              child: Text(
                                widget.userName.isNotEmpty ? widget.userName[0].toUpperCase() : 'U',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.userName,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: colors.foreground,
                                  ),
                                ),
                                Text(
                                  'ELLY ID . 100010001',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: colors.mutedForeground,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(LucideIcons.chevronRight, color: colors.mutedForeground, size: 16),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: gap),

                  // SYSTEM Collapsible Section
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(
                      'SYSTEM',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: colors.foreground,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: colors.border, width: 1),
                    ),
                    child: Column(
                      children: [
                        GestureDetector(
                          onTap: () => setState(() => _systemOpen = !_systemOpen),
                          behavior: HitTestBehavior.opaque,
                          child: Row(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  gradient: AppColors.deepPurpleGradient,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(LucideIcons.layoutPanelLeft, color: Colors.white, size: 20),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'System Controls',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: colors.foreground,
                                      ),
                                    ),
                                    Text(
                                      'Monitor and control system status',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: colors.mutedForeground,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                _systemOpen ? LucideIcons.chevronUp : LucideIcons.chevronDown,
                                color: colors.mutedForeground,
                                size: 16,
                              ),
                            ],
                          ),
                        ),
                        if (_systemOpen) ...[
                          const SizedBox(height: 12),
                          GestureDetector(
                            onTap: widget.onOpenConsole,
                            behavior: HitTestBehavior.opaque,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.centerLeft,
                                  end: Alignment.centerRight,
                                  colors: [
                                    Color.lerp(colors.surface, AppColors.primary, 0.22)!,
                                    colors.surface,
                                    colors.surface,
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppColors.primary.withValues(alpha: 0.40),
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  ConsoleIconCluster(size: 32, isDark: widget.darkMode),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'User Business Console',
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                            color: colors.foreground,
                                          ),
                                        ),
                                        Text(
                                          'Business · Intelligence · Workspace',
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: colors.mutedForeground,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(LucideIcons.chevronRight, color: AppColors.primary, size: 16),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  SizedBox(height: gap),

                  // AI Controls & Transparency
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(
                      'AI Controls & Transparency',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: colors.foreground,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: colors.border, width: 1),
                    ),
                    child: Column(
                      children: [
                        _buildActionRow(
                          icon: LucideIcons.shieldCheck,
                          title: 'AI Permissions',
                          subtitle: 'Control what Elly can access and do',
                          onTap: _openPermissionsPanel,
                          colors: colors,
                        ),
                        _buildActionRow(
                          icon: LucideIcons.history,
                          title: 'AI Logs & Transparency',
                          subtitle: "View Elly's activity and reasoning",
                          onTap: _openLogsPanel,
                          colors: colors,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: gap),

                  // SUMMARY
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(
                      'SUMMARY',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: colors.foreground,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: colors.border, width: 1),
                    ),
                    child: IntrinsicHeight(
                      child: Row(
                        children: [
                          Expanded(
                            child: _buildSummaryColumn(
                              'Permissions Active',
                              '$_activePermissionsCount',
                              AppColors.primary,
                              colors,
                            ),
                          ),
                          VerticalDivider(width: 1, thickness: 1, color: colors.border),
                          Expanded(
                            child: _buildSummaryColumn(
                              'Log Entries',
                              '16',
                              AppColors.primary,
                              colors,
                            ),
                          ),
                          VerticalDivider(width: 1, thickness: 1, color: colors.border),
                          Expanded(
                            child: _buildSummaryColumn(
                              'Memory status',
                              _memoryActive ? 'Active' : 'Paused',
                              _memoryActive ? colors.danger : colors.mutedForeground,
                              colors,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: gap),
                  const Spacer(),

                  // Bottom Actions (SOS & Sign Out)
                  GestureDetector(
                    onTap: _openSosPanel,
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      height: 44,
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: colors.border, width: 1),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(LucideIcons.asterisk, color: colors.danger, size: 16),
                          const SizedBox(width: 8),
                          Text(
                            'SOS & Emergency',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: colors.foreground,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),

                  GestureDetector(
                    onTap: widget.onSignOut,
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      height: 44,
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: colors.border, width: 1),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(LucideIcons.logOut, color: colors.danger, size: 16),
                          const SizedBox(width: 8),
                          Text(
                            'Sign out',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: colors.danger,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
          },
        ),
      ),
    );
  }

  Widget _buildActionRow({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    required ThemeColors colors,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppColors.deepPurpleGradient,
              ),
              child: Icon(icon, color: Colors.white, size: 16),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: colors.foreground,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 11,
                      color: colors.mutedForeground,
                    ),
                  ),
                ],
              ),
            ),
            Icon(LucideIcons.chevronRight, color: colors.mutedForeground, size: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryColumn(
    String label,
    String value,
    Color valueColor,
    ThemeColors colors,
  ) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: value == 'Active' || value == 'Paused' ? 16 : 18,
            fontWeight: FontWeight.w600,
            color: valueColor,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: colors.mutedForeground,
          ),
        ),
      ],
    );
  }
}

class _ProfileBox extends StatelessWidget {
  final String label;
  final String value;
  final bool isDark;

  const _ProfileBox({
    required this.label,
    required this.value,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final colors = ThemeColors(isDark);

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: colors.surface.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.border, width: 0.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: colors.mutedForeground,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.bold,
              color: colors.foreground,
            ),
          ),
        ],
      ),
    );
  }
}
