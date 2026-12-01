import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/constants/elly_data.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../widgets/primitives.dart';

class IntelligenceTab extends StatefulWidget {
  final bool isDark;
  final ValueChanged<PanelData> onShowPanel;

  const IntelligenceTab({
    super.key,
    required this.isDark,
    required this.onShowPanel,
  });

  @override
  State<IntelligenceTab> createState() => _IntelligenceTabState();
}

class _IntelligenceTabState extends State<IntelligenceTab> {
  String _selectedView = 'insights';

  void _openAreaPanel(HubArea area) {
    final colors = ThemeColors(widget.isDark);

    widget.onShowPanel(
      PanelData(
        title: '${area.label} Intelligence',
        description: 'Score ${area.score}/100',
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: colors.surface.withValues(alpha: widget.isDark ? 0.6 : 0.8),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: colors.border, width: 0.8),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconTile(
                icon: area.icon,
                tone: area.tone,
                isDark: widget.isDark,
                size: 40,
                iconSize: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  area.insight,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.4,
                    color: colors.foreground,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = ThemeColors(widget.isDark);

    return LayoutBuilder(
      builder: (context, constraints) {
        final hubSize = math.min(
          constraints.maxWidth * 0.65,
          (constraints.maxHeight * 0.30).clamp(155.0, 180.0),
        );

        return SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: IntrinsicHeight(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. Header
                  Text(
                    '3D Business Intelligence Hub',
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.bold,
                      color: colors.foreground,
                    ),
                  ),
                  Text(
                    'Tap any area to explore insights',
                    style: TextStyle(
                      fontSize: 11,
                      color: colors.mutedForeground,
                    ),
                  ),
                  const SizedBox(height: 6),

                  // 2. Interactive Orbit Hub (~30% smaller wheel)
                  Center(
                    child: SizedBox(
                      width: hubSize,
                      height: hubSize,
                      child: OrbitHub(
                        size: hubSize,
                        isDark: widget.isDark,
                        onSelect: _openAreaPanel,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),

        // Orbit hint
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(LucideIcons.hand, color: colors.mutedForeground, size: 12),
              const SizedBox(width: 4),
              Text(
                'Drag to rotate • Tap to explore',
                style: TextStyle(
                  fontSize: 10.5,
                  color: colors.mutedForeground,
                ),
              ),
            ],
          ),
        ),

        // 3. Live ELLY Intelligence (Increased size & spacing)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          decoration: BoxDecoration(
            color: colors.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: colors.border, width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Live ELLY Intelligence',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: colors.foreground,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: EllyData.liveScores.map((s) {
                  return Expanded(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 2.5),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: colors.surface.withValues(alpha: widget.isDark ? 0.4 : 0.7),
                        borderRadius: BorderRadius.circular(11),
                        border: Border.all(color: colors.border, width: 0.6),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconTile(
                            icon: s.icon,
                            tone: s.tone,
                            isDark: widget.isDark,
                            size: 26,
                            iconSize: 13,
                            borderRadius: 7,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            s.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 9.5,
                              color: colors.mutedForeground,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${s.score}',
                            style: TextStyle(
                              fontSize: 16.5,
                              fontWeight: FontWeight.bold,
                              height: 1.1,
                              color: colors.foreground,
                            ),
                          ),
                          const SizedBox(height: 1),
                          Text(
                            s.status,
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.bold,
                              color: s.tone.color(widget.isDark),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),

        // 4. Segmented Control & Details (stretched to footer, scrolls cleanly if short)
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: colors.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: colors.border, width: 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SegmentedControl<String>(
                  value: _selectedView,
                  isDark: widget.isDark,
                  onChanged: (val) => setState(() => _selectedView = val),
                  options: const [
                    SegmentOption('insights', 'AI Business Insights'),
                    SegmentOption('forecast', 'Forecast & Predictions'),
                  ],
                ),
                const SizedBox(height: 8),
                _selectedView == 'insights'
                    ? Column(
                        children: List.generate(EllyData.aiInsights.length, (i) {
                          final ins = EllyData.aiInsights[i];
                          return Container(
                            margin: EdgeInsets.only(bottom: i < EllyData.aiInsights.length - 1 ? 6 : 0),
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            decoration: BoxDecoration(
                              color: colors.surface.withValues(alpha: widget.isDark ? 0.4 : 0.7),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: colors.border, width: 0.6),
                            ),
                            child: Row(
                              children: [
                                IconTile(
                                  icon: ins.icon,
                                  tone: ins.tone,
                                  isDark: widget.isDark,
                                  size: 32,
                                  iconSize: 16,
                                  borderRadius: 16,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        ins.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w600,
                                          color: colors.foreground,
                                        ),
                                      ),
                                      const SizedBox(height: 1),
                                      Text(
                                        ins.detail,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 10.5,
                                          color: colors.mutedForeground,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: colors.success.withValues(alpha: 0.16),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    'Positive',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: colors.success,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      )
                    : Column(
                        children: [
                          ForecastChart(isDark: widget.isDark),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              _buildForecastStat(
                                '\$1.24M',
                                'Predicted Revenue',
                                '↑ 28% YoY',
                                colors,
                              ),
                              const SizedBox(width: 6),
                              _buildForecastStat(
                                '\$284K',
                                'Predicted Profit',
                                '↑ 18% YoY',
                                colors,
                              ),
                              const SizedBox(width: 6),
                              _buildForecastStat(
                                '18 Mos',
                                'Cash Runway',
                                'Healthy',
                                colors,
                              ),
                            ],
                          ),
                        ],
                      ),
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

  Widget _buildForecastStat(String value, String label, String note, ThemeColors colors) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: colors.border, width: 0.6),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: colors.foreground,
              ),
            ),
            const SizedBox(height: 1),
            Text(
              '$label · $note',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 8.5,
                color: colors.mutedForeground,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class OrbitHub extends StatefulWidget {
  final double size;
  final bool isDark;
  final ValueChanged<HubArea> onSelect;

  const OrbitHub({
    super.key,
    required this.size,
    required this.isDark,
    required this.onSelect,
  });

  @override
  State<OrbitHub> createState() => _OrbitHubState();
}

class _OrbitHubState extends State<OrbitHub> {
  double _rotation = -90;
  double? _dragStartX;
  double? _startRotation;
  bool _moved = false;

  @override
  Widget build(BuildContext context) {
    final colors = ThemeColors(widget.isDark);
    final center = widget.size / 2;
    final orbitRadius = widget.size * 0.37;
    final globeRadius = widget.size * 0.195;
    final nodeSize = (widget.size * 0.165).clamp(24.0, 32.0);
    const labelBoxW = 72.0;

    return GestureDetector(
      onHorizontalDragStart: (details) {
        _dragStartX = details.localPosition.dx;
        _startRotation = _rotation;
        _moved = false;
      },
      onHorizontalDragUpdate: (details) {
        if (_dragStartX == null || _startRotation == null) return;
        final dx = details.localPosition.dx - _dragStartX!;
        if (dx.abs() > 4) _moved = true;
        setState(() {
          _rotation = _startRotation! + dx * 0.7;
        });
      },
      onHorizontalDragEnd: (_) {
        _dragStartX = null;
        _startRotation = null;
      },
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            // Outer dashed-style orbit ring
            Container(
              width: orbitRadius * 2,
              height: orbitRadius * 2,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.35),
                  width: 1,
                ),
              ),
            ),

            // Ambient background blur/glow
            Container(
              width: globeRadius * 2.2,
              height: globeRadius * 2.2,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    colors.cyan.withValues(alpha: widget.isDark ? 0.35 : 0.2),
                    Colors.transparent,
                  ],
                ),
              ),
            ),

            // Central Brain Globe
            Container(
              width: globeRadius * 2,
              height: globeRadius * 2,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const RadialGradient(
                  colors: [
                    Color(0xFF22D3EE),
                    Color(0xFF8B5CF6),
                    Color(0xFF1E1035),
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: colors.cyan.withValues(alpha: 0.45),
                    blurRadius: 20,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: ClipOval(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      'assets/images/brain-globe.png',
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
                    ),
                    Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'ELLY',
                            style: TextStyle(
                              fontSize: (widget.size * 0.088).clamp(12.0, 17.0),
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.5,
                              color: Colors.white,
                              shadows: const [
                                Shadow(color: Colors.black87, blurRadius: 6),
                              ],
                            ),
                          ),
                          Text(
                            'AI Brain',
                            style: TextStyle(
                              fontSize: (widget.size * 0.052).clamp(8.0, 10.5),
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              shadows: const [
                                Shadow(color: Colors.black87, blurRadius: 4),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // 8 Orbiting Nodes (centered accurately by labelBoxW / 2)
            ...List.generate(EllyData.hubAreas.length, (i) {
              final area = EllyData.hubAreas[i];
              final angleDeg = _rotation + (i * 360 / EllyData.hubAreas.length);
              final angleRad = angleDeg * math.pi / 180;
              final left = center + orbitRadius * math.cos(angleRad) - (labelBoxW / 2);
              final top = center + orbitRadius * math.sin(angleRad) - (nodeSize / 2);

              final toneColor = area.tone.color(widget.isDark);

              return Positioned(
                left: left,
                top: top,
                width: labelBoxW,
                child: GestureDetector(
                  onTap: () {
                    if (!_moved) {
                      widget.onSelect(area);
                    }
                  },
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: nodeSize,
                        height: nodeSize,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: colors.frame,
                          border: Border.all(color: toneColor, width: 1.8),
                          boxShadow: [
                            BoxShadow(
                              color: toneColor.withValues(alpha: 0.4),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                        child: Center(
                          child: Icon(
                            area.icon,
                            color: toneColor,
                            size: nodeSize * 0.46,
                          ),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        area.label,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 8.5,
                          fontWeight: FontWeight.w600,
                          color: colors.foreground,
                          shadows: [
                            Shadow(
                              color: colors.frame,
                              blurRadius: 2,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class ForecastChart extends StatelessWidget {
  final bool isDark;

  const ForecastChart({super.key, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final colors = ThemeColors(isDark);
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(width: 10, height: 2, color: colors.info),
            const SizedBox(width: 4),
            Text('Historical', style: TextStyle(fontSize: 9.5, color: colors.mutedForeground)),
            const SizedBox(width: 10),
            Container(width: 10, height: 2, color: colors.success),
            const SizedBox(width: 4),
            Text('Forecast', style: TextStyle(fontSize: 9.5, color: colors.mutedForeground)),
            const SizedBox(width: 10),
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary.withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(width: 4),
            Text('Confidence', style: TextStyle(fontSize: 9.5, color: colors.mutedForeground)),
          ],
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: 64,
          width: double.infinity,
          child: CustomPaint(
            painter: _ForecastPainter(
              colors: colors,
              historical: const [210, 280, 300, 360, 390, 450, 560, 580],
              projected: const [580, 600, 660, 720, 760, 830, 920, 1010],
              upper: const [580, 640, 740, 840, 920, 1020, 1120, 1200],
              lower: const [580, 570, 590, 610, 620, 630, 640, 650],
            ),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: const ['Jan', 'Mar', 'May', 'Jul', 'Sep', 'Nov', 'Jan']
              .map((l) => Text(l, style: TextStyle(fontSize: 7.5, color: AppColors.darkMutedForeground)))
              .toList(),
        ),
      ],
    );
  }
}

class _ForecastPainter extends CustomPainter {
  final ThemeColors colors;
  final List<double> historical;
  final List<double> projected;
  final List<double> upper;
  final List<double> lower;

  _ForecastPainter({
    required this.colors,
    required this.historical,
    required this.projected,
    required this.upper,
    required this.lower,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const maxVal = 1250.0;
    final totalSteps = historical.length + projected.length - 2;
    final stepX = size.width / totalSteps;

    double toY(double v) => size.height - (v / maxVal) * size.height;

    // Draw confidence band polygon
    final bandPath = Path();
    for (int i = 0; i < upper.length; i++) {
      final x = (i + historical.length - 1) * stepX;
      final y = toY(upper[i]);
      if (i == 0) {
        bandPath.moveTo(x, y);
      } else {
        bandPath.lineTo(x, y);
      }
    }
    for (int i = lower.length - 1; i >= 0; i--) {
      final x = (i + historical.length - 1) * stepX;
      final y = toY(lower[i]);
      bandPath.lineTo(x, y);
    }
    bandPath.close();

    final bandPaint = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.25)
      ..style = PaintingStyle.fill;
    canvas.drawPath(bandPath, bandPaint);

    // Draw historical line
    final histPath = Path();
    for (int i = 0; i < historical.length; i++) {
      final x = i * stepX;
      final y = toY(historical[i]);
      if (i == 0) {
        histPath.moveTo(x, y);
      } else {
        histPath.lineTo(x, y);
      }
    }
    final histPaint = Paint()
      ..color = colors.info
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke;
    canvas.drawPath(histPath, histPaint);

    // Draw projected dashed line
    final projPaint = Paint()
      ..color = colors.success
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke;

    final projPath = Path();
    for (int i = 0; i < projected.length; i++) {
      final x = (i + historical.length - 1) * stepX;
      final y = toY(projected[i]);
      if (i == 0) {
        projPath.moveTo(x, y);
      } else {
        projPath.lineTo(x, y);
      }
    }
    canvas.drawPath(projPath, projPaint);
  }

  @override
  bool shouldRepaint(covariant _ForecastPainter oldDelegate) => true;
}
