import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/constants/elly_data.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../widgets/primitives.dart';

class BusinessTab extends StatefulWidget {
  final bool isDark;
  final ValueChanged<PanelData> onShowPanel;

  const BusinessTab({
    super.key,
    required this.isDark,
    required this.onShowPanel,
  });

  @override
  State<BusinessTab> createState() => _BusinessTabState();
}

class _BusinessTabState extends State<BusinessTab> {
  String _selectedView = 'attention';

  void _openCategoriesPanel() {
    final colors = ThemeColors(widget.isDark);

    widget.onShowPanel(
      PanelData(
        title: 'Business Categories',
        description: 'Manage categories and domains',
        child: GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            childAspectRatio: 2.5,
          ),
          itemCount: EllyData.categories.length,
          itemBuilder: (context, i) {
            final c = EllyData.categories[i];
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: colors.surface.withValues(alpha: widget.isDark ? 0.6 : 0.8),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: colors.border, width: 0.8),
              ),
              child: Row(
                children: [
                  IconTile(
                    icon: c.icon,
                    tone: c.tone,
                    isDark: widget.isDark,
                    size: 32,
                    iconSize: 16,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      c.label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: colors.foreground,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  void _openUpdatesPanel() {
    final colors = ThemeColors(widget.isDark);
    final isAttention = _selectedView == 'attention';

    widget.onShowPanel(
      PanelData(
        title: isAttention ? 'Needs Attention' : 'Recent Activity',
        description: isAttention ? '5 critical business updates' : 'Latest operational events',
        child: Column(
          children: isAttention
              ? EllyData.attentionItems.map((a) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: colors.surface.withValues(alpha: widget.isDark ? 0.6 : 0.8),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: colors.border, width: 0.8),
                    ),
                    child: Row(
                      children: [
                        IconTile(
                          icon: a.icon,
                          tone: a.tone,
                          isDark: widget.isDark,
                          size: 34,
                          iconSize: 17,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                a.title,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: colors.foreground,
                                ),
                              ),
                              const SizedBox(height: 1),
                              Text(
                                a.detail,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  color: colors.mutedForeground,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          a.tone == Tone.red ? LucideIcons.arrowDown : LucideIcons.arrowUp,
                          color: a.tone.color(widget.isDark),
                          size: 16,
                        ),
                      ],
                    ),
                  );
                }).toList()
              : EllyData.activityItems.map((act) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: colors.surface.withValues(alpha: widget.isDark ? 0.6 : 0.8),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: colors.border, width: 0.8),
                    ),
                    child: Row(
                      children: [
                        IconTile(
                          icon: act.icon,
                          tone: act.tone,
                          isDark: widget.isDark,
                          size: 34,
                          iconSize: 17,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                act.title,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: colors.foreground,
                                ),
                              ),
                              const SizedBox(height: 1),
                              Text(
                                act.time,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  color: colors.mutedForeground,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (act.amount != null)
                          Text(
                            act.amount!,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                              color: colors.foreground,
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
    final todayStr = DateFormat('MMMM d, yyyy').format(DateTime.now());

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
          // 1. Header Overview & Date
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Business Overview',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  height: 1.2,
                  color: colors.foreground,
                ),
              ),
              Text(
                'Today, $todayStr',
                style: TextStyle(
                  fontSize: 12,
                  color: colors.mutedForeground,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // 2. Health Score Card (rounded-2xl bg-card/90 p-3)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                HealthRing(score: 92, isDark: widget.isDark, size: 74),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Business Health Score',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: colors.foreground,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: colors.success.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Excellent ',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: colors.success,
                                  ),
                                ),
                                Icon(LucideIcons.star, color: colors.success, size: 12),
                              ],
                            ),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(LucideIcons.arrowUp, color: colors.success, size: 12),
                              const SizedBox(width: 2),
                              Text(
                                '8 pts ',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: colors.success,
                                ),
                              ),
                              Text(
                                'vs last week',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: colors.mutedForeground,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Your business is performing great!',
                        style: TextStyle(
                          fontSize: 12,
                          color: colors.mutedForeground,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // 3. 2x2 Key Metrics
          Row(
            children: [
              Expanded(
                child: _buildMetricCard(
                  label: 'Revenue (MTD)',
                  value: '\$128,540',
                  change: '12.4%',
                  icon: LucideIcons.chartColumn,
                  tone: Tone.green,
                  points: const [3, 4, 3.5, 5, 4.6, 6, 7],
                  colors: colors,
                  cardColor: cardColor,
                  pad: 12,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildMetricCard(
                  label: 'Profit (MTD)',
                  value: '\$32,760',
                  change: '8.7%',
                  icon: LucideIcons.piggyBank,
                  tone: Tone.green,
                  points: const [2, 3, 2.6, 4, 3.8, 5, 6],
                  colors: colors,
                  cardColor: cardColor,
                  pad: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _buildMetricCard(
                  label: 'Cash Flow',
                  value: '\$48,920',
                  change: '15.3%',
                  icon: LucideIcons.wallet,
                  tone: Tone.green,
                  points: const [2, 2.8, 2.4, 4, 4.4, 5.4, 6.4],
                  colors: colors,
                  cardColor: cardColor,
                  pad: 12,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildMetricCard(
                  label: 'Runway',
                  value: '18',
                  unit: 'Months',
                  progress: 75,
                  icon: LucideIcons.gauge,
                  tone: Tone.violet,
                  colors: colors,
                  cardColor: cardColor,
                  pad: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // 4. Business Categories Section (5x2 grid)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Business Categories',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: colors.foreground,
                ),
              ),
              GestureDetector(
                onTap: _openCategoriesPanel,
                behavior: HitTestBehavior.opaque,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Text(
                      'Manage',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                    SizedBox(width: 2),
                    Icon(LucideIcons.chevronRight, color: AppColors.primary, size: 14),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          _buildCategoryRow(EllyData.categories.sublist(0, 5), colors, cardColor, 8),
          const SizedBox(height: 6),
          _buildCategoryRow(EllyData.categories.sublist(5, 10), colors, cardColor, 8),
          const SizedBox(height: 10),

          // 5. Updates Card (Segmented + View All + 3 divided rows, stretched to footer)
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: SegmentedControl<String>(
                          value: _selectedView,
                          isDark: widget.isDark,
                          onChanged: (val) => setState(() => _selectedView = val),
                          options: [
                            SegmentOption('attention', 'Needs Attention (${EllyData.attentionItems.length})'),
                            const SegmentOption('activity', 'Recent Activity'),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: _openUpdatesPanel,
                        behavior: HitTestBehavior.opaque,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Text(
                              'View All',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary,
                              ),
                            ),
                            SizedBox(width: 2),
                            Icon(LucideIcons.chevronRight, color: AppColors.primary, size: 14),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  _selectedView == 'attention'
                      ? _buildAttentionList(3, colors)
                      : _buildActivityList(3, colors),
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

  Widget _buildCategoryRow(
    List<CategoryItem> items,
    ThemeColors colors,
    Color cardColor,
    double padV,
  ) {
    return Row(
      children: List.generate(items.length, (i) {
        final c = items[i];
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: i < items.length - 1 ? 6.0 : 0.0),
            child: GestureDetector(
              onTap: _openCategoriesPanel,
              behavior: HitTestBehavior.opaque,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 4, vertical: padV),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconTile(
                      icon: c.icon,
                      tone: c.tone,
                      isDark: widget.isDark,
                      size: 28,
                      iconSize: 14,
                      borderRadius: 8,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      c.label,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        height: 1.15,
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
    );
  }

  Widget _buildAttentionList(int count, ThemeColors colors) {
    final items = EllyData.attentionItems.take(count).toList();
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(items.length * 2 - 1, (idx) {
        if (idx.isOdd) {
          return Divider(color: colors.border, height: 1);
        }
        final a = items[idx ~/ 2];
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: [
              IconTile(
                icon: a.icon,
                tone: a.tone,
                isDark: widget.isDark,
                size: 32,
                iconSize: 16,
                borderRadius: 8,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      a.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: colors.foreground,
                      ),
                    ),
                    Text(
                      a.detail,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        color: colors.mutedForeground,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                a.tone == Tone.red ? LucideIcons.arrowDown : LucideIcons.arrowUp,
                color: a.tone.color(widget.isDark),
                size: 16,
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildActivityList(int count, ThemeColors colors) {
    final items = EllyData.activityItems.take(count).toList();
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(items.length * 2 - 1, (idx) {
        if (idx.isOdd) {
          return Divider(color: colors.border, height: 1);
        }
        final act = items[idx ~/ 2];
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: [
              IconTile(
                icon: act.icon,
                tone: act.tone,
                isDark: widget.isDark,
                size: 32,
                iconSize: 16,
                borderRadius: 8,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      act.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: colors.foreground,
                      ),
                    ),
                    Text(
                      act.time,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        color: colors.mutedForeground,
                      ),
                    ),
                  ],
                ),
              ),
              if (act.amount != null)
                Text(
                  act.amount!,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: colors.foreground,
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildMetricCard({
    required String label,
    required String value,
    String? change,
    String? unit,
    int? progress,
    List<double>? points,
    required IconData icon,
    required Tone tone,
    required ThemeColors colors,
    required Color cardColor,
    required double pad,
  }) {
    return Container(
      padding: EdgeInsets.all(pad),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  color: colors.mutedForeground,
                ),
              ),
              IconTile(
                icon: icon,
                tone: tone,
                isDark: widget.isDark,
                size: 24,
                iconSize: 14,
                borderRadius: 6,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: colors.foreground,
                  height: 1.15,
                ),
              ),
              if (unit != null) ...[
                const SizedBox(width: 4),
                Text(
                  unit,
                  style: TextStyle(
                    fontSize: 12,
                    color: colors.mutedForeground,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 4),
          if (points != null && change != null)
            SizedBox(
              height: 20,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(LucideIcons.arrowUp, color: colors.success, size: 12),
                      const SizedBox(width: 2),
                      Text(
                        change,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: colors.success,
                        ),
                      ),
                    ],
                  ),
                  Sparkline(points: points, color: colors.success),
                ],
              ),
            )
          else if (progress != null)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(top: 7, bottom: 7),
              height: 6,
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(3),
              ),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: progress / 100.0,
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
    );
  }
}

class HealthRing extends StatelessWidget {
  final int score;
  final bool isDark;
  final double size;

  const HealthRing({
    super.key,
    required this.score,
    this.isDark = true,
    this.size = 76,
  });

  @override
  Widget build(BuildContext context) {
    final colors = ThemeColors(isDark);
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size(size, size),
            painter: _RingPainter(
              progress: score / 100.0,
              trackColor: colors.surface,
              progressColor: colors.success,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$score',
                style: TextStyle(
                  fontSize: size * 0.31,
                  fontWeight: FontWeight.bold,
                  height: 1.0,
                  color: colors.foreground,
                ),
              ),
              Text(
                '/100',
                style: TextStyle(
                  fontSize: 10,
                  color: colors.mutedForeground,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final Color trackColor;
  final Color progressColor;

  _RingPainter({
    required this.progress,
    required this.trackColor,
    required this.progressColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final strokeW = size.width * 0.092;
    final radius = (size.width - strokeW) / 2;

    final trackPaint = Paint()
      ..color = trackColor
      ..strokeWidth = strokeW
      ..style = PaintingStyle.stroke;

    final progressPaint = Paint()
      ..color = progressColor
      ..strokeWidth = strokeW
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    canvas.drawCircle(center, radius, trackPaint);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.progressColor != progressColor;
}

class Sparkline extends StatelessWidget {
  final List<double> points;
  final Color color;

  const Sparkline({super.key, required this.points, required this.color});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 56,
      height: 20,
      child: CustomPaint(
        painter: _SparklinePainter(points: points, color: color),
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  final List<double> points;
  final Color color;

  _SparklinePainter({required this.points, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;
    final max = points.reduce(math.max);
    final min = points.reduce(math.min);
    final range = max - min == 0 ? 1.0 : max - min;

    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    final path = Path();
    for (int i = 0; i < points.length; i++) {
      final x = (i / (points.length - 1)) * size.width;
      final y = size.height - ((points[i] - min) / range) * (size.height - 4) - 2;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter oldDelegate) => true;
}
