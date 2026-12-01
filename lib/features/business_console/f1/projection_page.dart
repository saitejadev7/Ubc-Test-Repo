import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import 'financial_summary_bar.dart';
import 'input_panel.dart';
import 'output_panel.dart';
import 'sector_analysis_view.dart';
import 'projection_store.dart';

const _primaryTabs = [
  ('projection', 'Projection'),
  ('pl', 'P&L Forecast'),
  ('runway', 'Cash Runway'),
  ('summary', 'Summary'),
  ('documents', 'Documents'),
  ('your-data', 'Your Data'),
];
const _optionalTabs = [
  ('scenarios', 'Scenarios'),
  ('sensitivity', 'Sensitivity'),
  ('valuation', 'Valuation'),
];

class ProjectionPage extends StatefulWidget {
  const ProjectionPage({super.key, this.onReset, this.onAskElly});

  final VoidCallback? onReset;
  final VoidCallback? onAskElly;

  @override
  State<ProjectionPage> createState() => _ProjectionPageState();
}

class _ProjectionPageState extends State<ProjectionPage> {
  SectorId? _activeSector;
  final Set<String> _addedTabs = {};
  bool _showCompactInputs = false;

  Timer? _timer;
  late final ProjectionStore _store;
  String _lastKey = '';

  String _key(ProjectionStore s) =>
      '${s.growthRate}|${s.startingMRR}|${s.churnRate}|'
      '${s.cogsPercent}|${s.marketingSpend}|${s.payroll}|'
      '${s.forecastMonths}';

  @override
  void initState() {
    super.initState();
    _store = context.read<ProjectionStore>();
    _lastKey = _key(_store);
    _schedule(0);
    _store.addListener(_onStore);
  }

  void _onStore() {
    final k = _key(_store);
    if (k != _lastKey) {
      _lastKey = k;
      _schedule(400);
    }
  }

  void _schedule(int ms) {
    _timer?.cancel();
    _timer = Timer(
      Duration(milliseconds: ms),
      () => _store.fetchProphetForecast(),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _store.removeListener(_onStore);
    super.dispose();
  }

  Future<void> _confirmClear(ProjectionStore s) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: EW.bgRaise,
        title: Text(
          'Clear Data',
          style: EW.t(16, weight: FontWeight.w700),
        ),
        content: Text(
          'Clear all Financial Projections data? This resets your sliders, '
          'saved scenarios, and will restart onboarding.',
          style: EW.t(13, color: EW.fgMuted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('OK'),
          ),
        ],
      ),
    );

    if (ok == true) {
      s.reset();
      widget.onReset?.call();
    }
  }

  Widget _hoverAction({
    required VoidCallback onTap,
    required Widget Function(bool hovered) builder,
  }) {
    return _HoverAction(
      onTap: onTap,
      builder: builder,
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<ProjectionStore>();
    final isUser = s.accountType == AccountType.user;

    final visibleTabs = <(String, String)>[
      ..._primaryTabs,
      ..._optionalTabs.where((t) => _addedTabs.contains(t.$1)),
    ];
    final addable =
        _optionalTabs.where((t) => !_addedTabs.contains(t.$1)).toList();

    Widget tab((String, String) t) {
      final isActive = s.activeTab == t.$1;

      return _hoverAction(
        onTap: () => s.setActiveTab(t.$1),
        builder: (hovered) => AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 9,
          ),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: isActive ? EW.primary : Colors.transparent,
                width: 2,
              ),
            ),
          ),
          child: Text(
            t.$2,
            style: EW.t(
              12.5,
              weight: isActive ? FontWeight.w600 : FontWeight.w400,
              color: isActive
                  ? EW.primary
                  : (hovered ? EW.o(EW.fg, 0.8) : EW.fgMuted),
              letterSpacing: 0.4,
            ),
          ),
        ),
      );
    }

    final header = Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: const BoxDecoration(
        color: EW.surface1,
        border: Border(
          bottom: BorderSide(color: EW.hair),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final t in visibleTabs) tab(t),
                  if (isUser && addable.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(left: 4),
                      child: PopupMenuButton<String>(
                        tooltip: 'Add tool',
                        offset: const Offset(0, 30),
                        color: EW.bgRaise,
                        onSelected: (key) {
                          setState(() => _addedTabs.add(key));
                          s.setActiveTab(key);
                        },
                        itemBuilder: (_) => [
                          PopupMenuItem<String>(
                            enabled: false,
                            height: 28,
                            child: Text(
                              'ADD TOOL',
                              style: EW.t(
                                10,
                                weight: FontWeight.w600,
                                color: EW.fgMuted,
                                letterSpacing: 1.5,
                              ),
                            ),
                          ),
                          for (final t in addable)
                            PopupMenuItem<String>(
                              value: t.$1,
                              height: 36,
                              child: Text(
                                t.$2,
                                style: EW.t(12, color: EW.fgMuted),
                              ),
                            ),
                        ],
                        child: Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: EW.hair),
                          ),
                          child: const Icon(
                            Icons.add,
                            size: 12,
                            color: EW.fgMuted,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          _hoverAction(
            onTap: () => _confirmClear(s),
            builder: (hovered) => AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              margin: const EdgeInsets.only(left: 12),
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: EW.o(EW.danger, hovered ? 0.14 : 0.07),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: EW.o(EW.danger, hovered ? 0.50 : 0.25),
                ),
              ),
              child: Text(
                'Clear Data',
                style: EW.t(
                  11,
                  weight: FontWeight.w600,
                  color: EW.danger,
                ),
              ),
            ),
          ),
          if (_activeSector != null)
            _hoverAction(
              onTap: () => setState(() => _activeSector = null),
              builder: (hovered) => AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                margin: const EdgeInsets.only(left: 12),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: EW.o(EW.primary, hovered ? 0.18 : 0.10),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: EW.o(EW.primary, hovered ? 0.60 : 0.35),
                  ),
                ),
                child: Text(
                  '← Dashboard',
                  style: EW.t(
                    12,
                    weight: FontWeight.w600,
                    color: EW.primary,
                  ),
                ),
              ),
            ),
        ],
      ),
    );

    final activeTabLabel = visibleTabs
        .firstWhere((t) => t.$1 == s.activeTab,
            orElse: () => _primaryTabs.first)
        .$2;
    final compactHeader = Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: const BoxDecoration(
        color: EW.surface1,
        border: Border(bottom: BorderSide(color: EW.hair)),
      ),
      child: Row(
        children: [
          Expanded(
            child: PopupMenuButton<String>(
              tooltip: 'Select dashboard',
              color: EW.bgRaise,
              onSelected: (key) {
                if (key == '__clear_data') {
                  _confirmClear(s);
                } else if (key == '__back_to_dashboard') {
                  setState(() => _activeSector = null);
                } else {
                  if (isUser && _optionalTabs.any((tab) => tab.$1 == key)) {
                    setState(() => _addedTabs.add(key));
                  }
                  s.setActiveTab(key);
                }
              },
              itemBuilder: (_) => [
                PopupMenuItem<String>(
                  enabled: false,
                  height: 30,
                  child: Text('DASHBOARDS',
                      style:
                          EW.t(10, weight: FontWeight.w700, color: EW.fgMuted)),
                ),
                for (final t in visibleTabs)
                  PopupMenuItem<String>(
                    value: t.$1,
                    height: 40,
                    child: Row(
                      children: [
                        Icon(
                          s.activeTab == t.$1
                              ? Icons.check_circle
                              : Icons.circle_outlined,
                          size: 15,
                          color: s.activeTab == t.$1 ? EW.primary : EW.fgFaint,
                        ),
                        const SizedBox(width: 8),
                        Text(t.$2, style: EW.t(12, color: EW.fg)),
                      ],
                    ),
                  ),
                if (isUser && addable.isNotEmpty) ...[
                  const PopupMenuDivider(),
                  PopupMenuItem<String>(
                    enabled: false,
                    height: 30,
                    child: Text('ADD TOOL',
                        style: EW.t(10,
                            weight: FontWeight.w700, color: EW.fgMuted)),
                  ),
                  for (final t in addable)
                    PopupMenuItem<String>(
                      value: t.$1,
                      height: 40,
                      child: Text(t.$2, style: EW.t(12, color: EW.fg)),
                    ),
                ],
                const PopupMenuDivider(),
                const PopupMenuItem<String>(
                  value: '__clear_data',
                  child: Row(
                    children: [
                      Icon(Icons.delete_outline, size: 16),
                      SizedBox(width: 8),
                      Text('Clear Data'),
                    ],
                  ),
                ),
                if (_activeSector != null)
                  const PopupMenuItem<String>(
                    value: '__back_to_dashboard',
                    child: Row(
                      children: [
                        Icon(Icons.arrow_back, size: 16),
                        SizedBox(width: 8),
                        Text('Back to Dashboard'),
                      ],
                    ),
                  ),
              ],
              child: Container(
                height: 36,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: EW.w(0.045),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: EW.hair),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.dashboard_outlined,
                        size: 16, color: EW.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(activeTabLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style:
                              EW.t(12, weight: FontWeight.w600, color: EW.fg)),
                    ),
                    const Icon(Icons.expand_more, size: 18, color: EW.fgMuted),
                  ],
                ),
              ),
            ),
          ),
          if (widget.onAskElly != null)
            IconButton(
              tooltip: 'Ask ELLY',
              onPressed: widget.onAskElly,
              icon: const Icon(Icons.auto_awesome, size: 18),
              color: EW.primary,
              visualDensity: VisualDensity.compact,
            ),
        ],
      ),
    );

    final results = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const FinancialSummaryBar(),
        Expanded(
          child: _activeSector != null && s.activeTab == 'projection'
              ? SectorAnalysisView(sector: _activeSector!, inputs: s.inputs)
              : OutputPanel(activeTab: s.activeTab),
        ),
      ],
    );
    final inputPanel = InputPanel(
      onSensitivityClick: () => s.setActiveTab('sensitivity'),
      activeSector: _activeSector,
      setActiveSector: (v) => setState(() => _activeSector = v),
    );
    final content = Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [inputPanel, Expanded(child: results)],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 760;
        final phone = constraints.maxWidth < 520;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            phone ? compactHeader : header,
            if (compact)
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(value: true, label: Text('Inputs')),
                    ButtonSegment(value: false, label: Text('Results')),
                  ],
                  selected: {_showCompactInputs},
                  onSelectionChanged: (selection) => setState(
                    () => _showCompactInputs = selection.first,
                  ),
                ),
              ),
            Expanded(
              child: compact
                  ? (_showCompactInputs
                      ? InputPanel(
                          width: null,
                          onSensitivityClick: () {
                            s.setActiveTab('sensitivity');
                            setState(() => _showCompactInputs = false);
                          },
                          activeSector: _activeSector,
                          setActiveSector: (v) =>
                              setState(() => _activeSector = v),
                        )
                      : results)
                  : content,
            ),
          ],
        );
      },
    );
  }
}

class _HoverAction extends StatefulWidget {
  const _HoverAction({
    required this.onTap,
    required this.builder,
  });

  final VoidCallback onTap;
  final Widget Function(bool hovered) builder;

  @override
  State<_HoverAction> createState() => _HoverActionState();
}

class _HoverActionState extends State<_HoverAction> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: widget.builder(_hovered),
      ),
    );
  }
}
