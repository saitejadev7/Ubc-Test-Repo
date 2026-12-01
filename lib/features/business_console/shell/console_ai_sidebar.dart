import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import '../core/api.dart';
import '../core/glass.dart';
import '../core/nav_store.dart';
import '../core/theme.dart';
import '../f1/projection_store.dart';
import 'ai_hint_block.dart';

const _toolTips = <ConsoleTool, List<String>>{
  ConsoleTool.home: [
    'Use the Financial Projection Engine to model revenue and run scenario analysis.',
    'Import bank statements in Personal Finance to track spending automatically.',
    'Explore scenarios to stress-test your financial plans.',
  ],
  ConsoleTool.personal: [
    'Import your bank statement to get AI-powered category insights.',
    'Set budgets for each category to track overspending in real time.',
    'Review the Cash Flow tab to spot monthly income & expense trends.',
  ],
  ConsoleTool.investment: [
    'Add holdings or import a CSV — Elly tailors analysis to your real portfolio.',
    'Open the AI Scenarios tab for a full Llama-powered portfolio review.',
    'Onboarding context (age, horizon, goals) is automatically included in every prompt.',
  ],
  ConsoleTool.revenue: [
    'Ask Elly to explain revenue changes using your recorded payments and invoices.',
    'Check which invoices are pending or overdue and plan follow-up.',
    'Review recurring revenue and client or payment source concentration.',
  ],
};

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text(text.toUpperCase(),
            style: EW.t(9.5,
                weight: FontWeight.w700,
                color: EW.primary,
                letterSpacing: 1.05)),
      );
}

class _SubHeader extends StatelessWidget {
  const _SubHeader(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(text.toUpperCase(),
            style: EW.t(9.5,
                weight: FontWeight.w700,
                color: EW.fgFaint,
                letterSpacing: 0.76)),
      );
}

class _QuickActionBtn extends StatelessWidget {
  const _QuickActionBtn(
      {required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Hoverable(
        onTap: onTap,
        builder: (_, h) => AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: h ? EW.surface3 : EW.surface2,
            borderRadius: BorderRadius.circular(7),
            border: Border.all(color: EW.w(h ? 0.14 : 0.09)),
          ),
          child: Row(
            children: [
              Icon(icon, size: 13, color: h ? EW.primary : EW.fg2),
              const SizedBox(width: 8),
              Expanded(
                child: Text(label,
                    style: EW.t(11.5,
                        weight: FontWeight.w600,
                        color: h ? EW.primary : EW.fg2,
                        letterSpacing: 0.1)),
              ),
            ],
          ),
        ),
      );
}

/// Right-hand "Ask Elly" panel (180px). Feature 2/3 specific branches
/// (personal-finance and investment AI calls) arrive with those features.
class ConsoleAISidebar extends StatefulWidget {
  const ConsoleAISidebar({
    super.key,
    required this.activeTool,
    this.compact = false,
    this.width = 180,
  });
  final ConsoleTool activeTool;
  final bool compact;
  final double width;

  @override
  State<ConsoleAISidebar> createState() => _ConsoleAISidebarState();
}

class _ConsoleAISidebarState extends State<ConsoleAISidebar> {
  final _controller = TextEditingController();
  late final FocusNode _focus;
  bool _loading = false;
  AnalysisResult? _result;
  String? _error;

  @override
  void initState() {
    super.initState();
    // Enter submits, Shift+Enter inserts a newline (as in the React textarea).
    _focus = FocusNode(onKeyEvent: (node, event) {
      if (event is KeyDownEvent &&
          event.logicalKey == LogicalKeyboardKey.enter &&
          !HardwareKeyboard.instance.isShiftPressed) {
        _ask();
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored;
    });
    _controller.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  // Personal Finance and Investment use their dedicated feature chat pages.
  bool get _askSupported =>
      widget.activeTool != ConsoleTool.personal &&
      widget.activeTool != ConsoleTool.investment;

  Future<void> _ask() async {
    final q = _controller.text.trim();
    if (q.isEmpty || _loading || !_askSupported) return;
    setState(() {
      _loading = true;
      _error = null;
      _result = null;
    });
    try {
      if (widget.activeTool == ConsoleTool.revenue) {
        final res = await http.post(
          Uri.parse('$apiBase/revenue/ask'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'question': q}),
        ).timeout(const Duration(seconds: 45));
        if (res.statusCode < 200 || res.statusCode >= 300) {
          throw Exception('Server error: ${res.statusCode} ${res.body}');
        }
        final decoded = jsonDecode(res.body) as Map<String, dynamic>;
        if (mounted) {
          setState(() => _result = AnalysisResult(
                analysisShort: '${decoded['answer'] ?? 'Elly could not prepare a response.'}',
                analysisDetailed: '',
                positives: const [],
                negatives: const [],
                nextSteps: const [],
              ));
        }
        return;
      }
      final res = await http.post(
        Uri.parse('$apiBase/analyze'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'question': q,
          'use_web_context': false,
          'starting_mrr': 18000,
          'growth_rate': 8,
          'churn_rate': 3,
          'cogs_percent': 22,
          'marketing_spend': 4000,
          'payroll': 35000,
          'months': 12,
        }),
      );
      if (res.statusCode < 200 || res.statusCode >= 300) {
        throw Exception('Server error: ${res.statusCode} ${res.body}');
      }
      final parsed =
          AnalysisResult.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
      if (mounted) setState(() => _result = parsed);
    } catch (e) {
      if (mounted) {
        setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tool = widget.activeTool;
    final store = context.read<ProjectionStore>();
    final disabled =
        _loading || _controller.text.trim().isEmpty || !_askSupported;

    return SizedBox(
      width: widget.compact ? double.infinity : widget.width,
      child: GlassChrome(
        border: widget.compact
            ? const Border(top: BorderSide(color: EW.hair))
            : const Border(left: BorderSide(color: EW.hair)),
        child: Column(
          children: [
            // Ask Elly
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: EW.hair))),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _SectionHeader('Ask Elly'),
                  TextField(
                    controller: _controller,
                    focusNode: _focus,
                    enabled: !_loading,
                    minLines: 3,
                    maxLines: 5,
                    style: EW.t(12, height: 1.55),
                    cursorColor: EW.primary,
                    decoration: InputDecoration(
                      hintText: tool == ConsoleTool.revenue
                          ? 'Ask about invoices or revenue…'
                          : 'Ask about your financial outlook…',
                      hintStyle: EW.t(12, color: EW.fgFaint, height: 1.55),
                      isDense: true,
                      filled: true,
                      fillColor: EW.w(0.06),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: EW.hair)),
                      enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: EW.hair)),
                      disabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: EW.hair)),
                      focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide:
                              BorderSide(color: EW.o(EW.primary, 0.45))),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Hoverable(
                    onTap: disabled ? null : _ask,
                    cursor: disabled
                        ? SystemMouseCursors.forbidden
                        : SystemMouseCursors.click,
                    builder: (_, h) => AnimatedOpacity(
                      duration: const Duration(milliseconds: 150),
                      opacity: !disabled && h ? 0.9 : 1,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: disabled ? EW.w(0.06) : EW.primary,
                          borderRadius: BorderRadius.circular(7),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (_loading) ...[
                              Spinner(
                                  color: disabled ? EW.fgFaint : EW.primaryFg),
                              const SizedBox(width: 6),
                              Text('Thinking…',
                                  style: EW.t(12,
                                      weight: FontWeight.w600,
                                      color: EW.fgFaint)),
                            ] else
                              Text('Ask Elly',
                                  style: EW.t(12,
                                      weight: FontWeight.w600,
                                      color: disabled
                                          ? EW.fgFaint
                                          : EW.primaryFg)),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (!_askSupported && !_loading)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        'Elly for this tool arrives with its feature port.',
                        style: EW.t(10.5, color: EW.fgMuted, height: 1.55),
                      ),
                    ),
                ],
              ),
            ),

            // Response / Suggestions
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                    border: Border(bottom: BorderSide(color: EW.hair))),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_error != null) ...[
                        const _SectionHeader('Error'),
                        Text(_error!, style: EW.t(11.5, color: EW.danger)),
                      ] else if (_result != null) ...[
                        const _SectionHeader("Elly's Response"),
                        Text(_result!.analysisShort,
                            style: EW.t(12, color: EW.fg2, height: 1.65)),
                        if (_result!.nextSteps.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          const _SubHeader('Next Steps'),
                          for (final s in _result!.nextSteps.take(2))
                            Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Text('→ $s',
                                  style: EW.t(11,
                                      color: EW.fgMuted, height: 1.55)),
                            ),
                        ],
                      ] else ...[
                        const _SectionHeader('Elly Suggestions'),
                        if (tool == ConsoleTool.projection)
                          const AIHintBlock()
                        else
                          for (final tip in _toolTips[tool] ?? const <String>[])
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Text.rich(TextSpan(
                                style:
                                    EW.t(11.5, color: EW.fgMuted, height: 1.65),
                                children: [
                                  TextSpan(
                                      text: '→ ',
                                      style: EW.t(11.5,
                                          color: EW.primary, height: 1.65)),
                                  TextSpan(text: tip),
                                ],
                              )),
                            ),
                      ],
                    ],
                  ),
                ),
              ),
            ),

            // Quick actions
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _SectionHeader('Quick Actions'),
                  if (tool == ConsoleTool.projection) ...[
                    _QuickActionBtn(
                        icon: Icons.trending_down,
                        label: 'Apply Bear Scenario',
                        onTap: () =>
                            store.setActiveScenario(ScenarioPreset.bear)),
                    const SizedBox(height: 6),
                    _QuickActionBtn(
                        icon: Icons.bar_chart,
                        label: 'Apply Base Scenario',
                        onTap: () =>
                            store.setActiveScenario(ScenarioPreset.base)),
                    const SizedBox(height: 6),
                    _QuickActionBtn(
                        icon: Icons.trending_up,
                        label: 'Apply Bull Scenario',
                        onTap: () =>
                            store.setActiveScenario(ScenarioPreset.bull)),
                  ],
                  if (tool == ConsoleTool.home)
                    Text('Select a tool to see quick actions.',
                        style: EW.t(11.5, color: EW.fgMuted, height: 1.65)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
