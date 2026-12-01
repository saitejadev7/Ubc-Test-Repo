import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../core/constants/elly_data.dart';
import '../core/theme/app_colors.dart';
import '../widgets/primitives.dart';

class EcosystemScreen extends StatefulWidget {
  final VoidCallback onBack;
  final VoidCallback onOpenConsole;
  final bool isDark;
  final ValueChanged<PanelData> onShowPanel;

  const EcosystemScreen({
    super.key,
    required this.onBack,
    required this.onOpenConsole,
    required this.onShowPanel,
    this.isDark = true,
  });

  @override
  State<EcosystemScreen> createState() => _EcosystemScreenState();
}

class _EcosystemScreenState extends State<EcosystemScreen> {
  late List<KitchenDeviceItem> _devices;

  @override
  void initState() {
    super.initState();
    _devices = EllyData.createInitialKitchenDevices();
  }

  int get _chargingCount => _devices.where((d) => d.enabled).length;

  void _openKitchenPanel() {
    final colors = ThemeColors(widget.isDark);

    widget.onShowPanel(
      PanelData(
        title: 'Kitchen Appliances and Utensils',
        description: '$_chargingCount of ${_devices.length} devices drawing wireless power',
        child: StatefulBuilder(
          builder: (ctx, setPanelState) {
            return Column(
              children: _devices.map((d) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: colors.surface.withValues(alpha: widget.isDark ? 0.6 : 0.8),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: colors.border, width: 1),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: d.enabled
                              ? AppColors.primary.withValues(alpha: 0.25)
                              : colors.card,
                        ),
                        child: Center(
                          child: Icon(
                            LucideIcons.zap,
                            color: d.enabled ? AppColors.primary : colors.mutedForeground,
                            size: 18,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              d.name,
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.bold,
                                color: colors.foreground,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${d.detail} · ${d.enabled ? 'Powering' : 'Idle'}',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: colors.mutedForeground,
                              ),
                            ),
                          ],
                        ),
                      ),
                      EllySwitch(
                        value: d.enabled,
                        isDark: widget.isDark,
                        onChanged: (val) {
                          setPanelState(() {
                            d.enabled = val;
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

  @override
  Widget build(BuildContext context) {
    final colors = ThemeColors(widget.isDark);
    final cardColor = colors.card.withValues(alpha: widget.isDark ? 0.80 : 0.90);

    return Container(
      color: colors.frame.withValues(alpha: 0.60),
      child: SafeArea(
        child: SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Back button (size-9)
              Align(
                alignment: Alignment.centerLeft,
                child: GestureDetector(
                  onTap: widget.onBack,
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: colors.surface,
                    ),
                    child: Center(
                      child: Icon(LucideIcons.chevronLeft, color: colors.foreground, size: 16),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Title (text-xl font-bold)
              Row(
                children: [
                  Text(
                    'Wireless ',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: colors.foreground,
                    ),
                  ),
                  const Text(
                    'Power',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                  Text(
                    ' Ecosystem',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: colors.foreground,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Phases Section Header
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 2),
                child: Text(
                  'Phases',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Phases Card (rounded-3xl border border-border bg-card/80 p-4)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: colors.border, width: 1),
                ),
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: _openKitchenPanel,
                      behavior: HitTestBehavior.opaque,
                      child: Row(
                        children: [
                          Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              gradient: AppColors.deepPurpleGradient,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primary.withValues(alpha: 0.5),
                                  blurRadius: 24,
                                ),
                              ],
                            ),
                            child: const Center(
                              child: Icon(Icons.bolt_rounded, color: Colors.white, size: 28),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary.withValues(alpha: 0.25),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: const Text(
                                    'Phase 1 · Live',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    'Kitchen Appliances and Utensils',
                                    style: TextStyle(
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.bold,
                                      color: colors.foreground,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Tap to manage Kitchen devices',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: colors.mutedForeground,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            width: 20,
                            height: 20,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: colors.border, width: 1),
                            ),
                            child: Center(
                              child: Icon(
                                LucideIcons.chevronRight,
                                color: colors.mutedForeground,
                                size: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.only(top: 12),
                      decoration: BoxDecoration(
                        border: Border(top: BorderSide(color: colors.border, width: 1)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Coming soon',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary.withValues(alpha: 0.8),
                            ),
                          ),
                          const SizedBox(height: 12),
                          IntrinsicHeight(
                            child: Row(
                              children: [
                                _buildPhaseItem(LucideIcons.bike, 'Phase 2', 'E-bike Charging', colors),
                                VerticalDivider(width: 1, thickness: 1, color: colors.border),
                                _buildPhaseItem(LucideIcons.bot, 'Phase 3', 'Robotics Charging', colors),
                                VerticalDivider(width: 1, thickness: 1, color: colors.border),
                                _buildPhaseItem(LucideIcons.cpu, 'Phase 4', 'IoT Devices', colors),
                                VerticalDivider(width: 1, thickness: 1, color: colors.border),
                                _buildPhaseItem(LucideIcons.car, 'Phase 5', 'EV Charging', colors),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Quick Actions Header (mt-8 font-semibold)
              Text(
                'Quick Actions',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: colors.foreground,
                ),
              ),
              const SizedBox(height: 12),

              // Quick Action Cards (grid grid-cols-2 gap-4, fixed h-40 = 160px)
              Row(
                children: [
                  // User Business Console Card
                  Expanded(
                    child: GestureDetector(
                      onTap: widget.onOpenConsole,
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        height: 160,
                        clipBehavior: Clip.antiAlias,
                        decoration: BoxDecoration(
                          color: colors.card,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: AppColors.primary.withValues(alpha: 0.5),
                            width: 1,
                          ),
                        ),
                        child: Stack(
                          children: [
                            Positioned.fill(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: RadialGradient(
                                    center: const Alignment(0, -0.2),
                                    radius: 0.85,
                                    colors: [
                                      AppColors.primary.withValues(alpha: widget.isDark ? 0.35 : 0.18),
                                      Colors.transparent,
                                    ],
                                    stops: const [0.0, 0.75],
                                  ),
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                              child: Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    ConsoleIconCluster(size: 44, isDark: widget.isDark),
                                    const SizedBox(height: 12),
                                    Text(
                                      'User Business Console',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        height: 1.2,
                                        color: colors.foreground,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Business · Intelligence · Workspace',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: colors.mutedForeground,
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
                  const SizedBox(width: 16),

                  // InMessage Card (Coming Soon, blurred)
                  Expanded(
                    child: Opacity(
                      opacity: 0.70,
                      child: ImageFiltered(
                        imageFilter: ImageFilter.blur(sigmaX: 1.5, sigmaY: 1.5),
                        child: Container(
                          height: 160,
                          clipBehavior: Clip.antiAlias,
                          decoration: BoxDecoration(
                            color: colors.card.withValues(alpha: widget.isDark ? 0.60 : 0.85),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: colors.border, width: 1),
                          ),
                          child: Stack(
                            children: [
                              Positioned.fill(
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: RadialGradient(
                                      center: const Alignment(0, -0.2),
                                      radius: 0.85,
                                      colors: [
                                        colors.success.withValues(alpha: 0.18),
                                        Colors.transparent,
                                      ],
                                      stops: const [0.0, 0.75],
                                    ),
                                  ),
                                ),
                              ),
                              Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      LucideIcons.messageSquareText,
                                      color: colors.success,
                                      size: 40,
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      'InMessage',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: colors.foreground,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPhaseItem(IconData icon, String phase, String label, ThemeColors colors) {
    return Expanded(
      child: Opacity(
        opacity: 0.70,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: colors.mutedForeground, size: 16),
              const SizedBox(height: 4),
              Text(
                phase,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: colors.foreground,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 9,
                  color: colors.mutedForeground,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
