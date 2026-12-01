import 'dart:convert';
import 'dart:math' as math;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import '../core/api.dart';
import '../core/format.dart';
import '../core/glass.dart';
import '../core/onboarding_primitives.dart';
import '../core/profile_presets.dart';
import '../core/theme.dart';
import 'projection_store.dart';

class _OB {
  _OB(ProfilePreset p)
      : revenue = p.revenue,
        growthRate = p.growthRate,
        churnRate = p.churnRate,
        months = p.months,
        useCOGS = p.useCOGS,
        cogsPercent = p.cogsPercent,
        useMarketing = p.useMarketing,
        marketingSpend = p.marketingSpend,
        usePayroll = p.usePayroll,
        payroll = p.payroll;
  double revenue, growthRate, churnRate, cogsPercent, marketingSpend, payroll;
  int months;
  bool useCOGS, useMarketing, usePayroll;
}

double _parsePercentFraction(String s) =>
    (double.tryParse(s.replaceAll(RegExp(r'[^0-9.\-]'), '')) ?? double.nan) / 100;

class OnboardingFlow extends StatefulWidget {
  const OnboardingFlow({
    super.key,
    required this.onComplete,
    required this.onBack,
    this.initialValues,
  });
  final VoidCallback onComplete, onBack;
  final ProfilePreset? initialValues;

  @override
  State<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends State<OnboardingFlow> {
  int _step = 1;
  late final _OB _s = _OB(widget.initialValues ?? defaultPreset);

  void _patch(VoidCallback f) => setState(f);

  void _complete() {
    final store = context.read<ProjectionStore>();
    store
      ..setStartingMRR(_s.revenue)
      ..setGrowthRate(_s.growthRate * 100)
      ..setChurnRate(_s.churnRate)
      ..setCogsPercent(_s.useCOGS ? _s.cogsPercent * 100 : 0)
      ..setMarketingSpend(_s.useMarketing ? _s.marketingSpend : 0)
      ..setPayroll(_s.usePayroll ? _s.payroll : 0)
      ..setForecastMonths(_s.months)
      ..saveCustomSnapshot();
    store.fetchProphetForecast();

    // saveForecastConfig(...).catch(() => {}) — fire and forget.
    http
        .post(
          Uri.parse('$apiBase/forecast/config'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'starting_mrr': _s.revenue,
            'growth_rate': _s.growthRate * 100,
            'churn_rate': _s.churnRate,
            'cogs_percent': _s.useCOGS ? _s.cogsPercent * 100 : 0,
            'marketing_spend': _s.useMarketing ? _s.marketingSpend : 0,
            'payroll': _s.usePayroll ? _s.payroll : 0,
            'months': _s.months,
            'user_id': 'demo-user',
          }),
        )
        .catchError((_) => http.Response('', 500));

    widget.onComplete();
  }

  void _applyImportedData(
      Map<String, dynamic> payload, ImportedFinancialSummary summary) {
    final store = context.read<ProjectionStore>();
    store.setUploadedDataset(payload);
    setState(() {
      if (summary.startingRevenue != null) {
        _s.revenue = summary.startingRevenue!;
      }
      if (summary.growthRatePercent != null) {
        _s.growthRate = (summary.growthRatePercent! / 100).clamp(0.0, 0.3);
      }
      if (summary.expenseRatioPercent != null) {
        _s.useCOGS = true;
        _s.cogsPercent = (summary.expenseRatioPercent! / 100).clamp(0.0, 0.8);
      }
      if (summary.forecastMonths != null) {
        _s.months = summary.forecastMonths!.clamp(3, 36);
      }
      _step = 2;
    });
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<ProjectionStore>();
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 512),
          child: Glass(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                OBProgressBar(step: _step, total: 3),
                if (_step == 1)
                  ImportFinancialDataStep(
                    initialPayload: store.uploadedDataset,
                    onBack: widget.onBack,
                    onSkip: () => setState(() => _step = 2),
                    onApplied: _applyImportedData,
                  ),
                if (_step == 2) _revenueStep(),
                if (_step == 3) _costsStep(),
                if (_step == 2)
                  OBNavRow(
                    onBack: () => setState(() => _step = 1),
                    onNext: () => setState(() => _step = 3),
                    nextLabel: 'Next →',
                  ),
                if (_step == 3)
                  OBNavRow(
                    onBack: () => setState(() => _step = 2),
                    onNext: _complete,
                    nextLabel: 'Finish →',
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _revenueStep() {
    final s = _s;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const OBStepHeader(
          currentStep: 2,
          of: 3,
          title: 'Revenue & Growth',
          sub: 'Set your starting revenue and growth expectations.',
        ),
        OBSlider(
          label: 'Starting Monthly Revenue',
          value: s.revenue,
          min: 500,
          max: math.max(150000.0, (s.revenue / 50000).ceil() * 50000.0),
          step: 500,
          format: formatDollars,
          onChanged: (v) => _patch(() => s.revenue = v),
        ),
        OBSlider(
          label: 'Monthly Growth Rate',
          value: s.growthRate, min: 0, max: 0.3, step: 0.005,
          format: formatPercent,
          parse: _parsePercentFraction,
          onChanged: (v) => _patch(() => s.growthRate = v),
        ),
        OBSlider(
          label: 'Monthly Churn Rate',
          value: s.churnRate, min: 0, max: 20, step: 0.5,
          format: (v) => '${v.toStringAsFixed(2)}%',
          onChanged: (v) => _patch(() => s.churnRate = v),
        ),
        OBSlider(
          label: 'Forecast Period',
          value: s.months.toDouble(), min: 3, max: 36, step: 3,
          format: formatMonths,
          onChanged: (v) => _patch(() => s.months = v.round()),
        ),
        OBTip(
          text: s.growthRate >= 0.08
              ? '${formatPercent(s.growthRate)}/mo is strong growth — great for early-stage. Ensure your cost base scales slower than revenue.'
              : 'Conservative ${formatPercent(s.growthRate)}/mo — solid for a stable base. Ensure costs don\'t outpace revenue.',
        ),
      ],
    );
  }

  Widget _costsStep() {
    final s = _s;
    final totalExpenses = (s.useCOGS ? s.revenue * s.cogsPercent : 0) +
        (s.useMarketing ? s.marketingSpend : 0) +
        (s.usePayroll ? s.payroll : 0);
    final over = totalExpenses > s.revenue;
    final tip = (!s.useCOGS && !s.useMarketing && !s.usePayroll)
        ? 'No costs toggled on — add at least one for a realistic forecast.'
        : over
            ? '⚠️ Expenses (${formatDollars(totalExpenses.roundToDouble())}) exceed starting revenue (${formatDollars(s.revenue)}). Strong growth needed to break even.'
            : 'Healthy starting margin. With ${formatPercent(s.growthRate)}/mo revenue growth vs fixed costs, revenue should pull ahead.';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const OBStepHeader(
          currentStep: 3,
          of: 3,
          title: 'Costs & Expenses',
          sub: "Toggle anything that doesn't apply — it'll be excluded.",
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 20),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OBToggle(label: 'COGS %', on: s.useCOGS, toggle: () => _patch(() => s.useCOGS = !s.useCOGS)),
              OBToggle(label: 'Marketing', on: s.useMarketing, toggle: () => _patch(() => s.useMarketing = !s.useMarketing)),
              OBToggle(label: 'Payroll', on: s.usePayroll, toggle: () => _patch(() => s.usePayroll = !s.usePayroll)),
            ],
          ),
        ),
        OBSlider(
          label: 'COGS %',
          hint: 'Cost of Goods Sold as % of revenue',
          value: s.cogsPercent, min: 0, max: 0.8, step: 0.01,
          format: formatPercent,
          parse: _parsePercentFraction,
          disabled: !s.useCOGS,
          onChanged: (v) => _patch(() => s.cogsPercent = v),
        ),
        OBSlider(
          label: 'Marketing Spend',
          hint: 'Ads, tools and events per month',
          value: s.marketingSpend, min: 0, max: 50000, step: 500,
          format: formatDollars,
          disabled: !s.useMarketing,
          onChanged: (v) => _patch(() => s.marketingSpend = v),
        ),
        OBSlider(
          label: 'Payroll',
          hint: 'Total salary costs per month',
          value: s.payroll, min: 0, max: 200000, step: 1000,
          format: formatDollars,
          disabled: !s.usePayroll,
          onChanged: (v) => _patch(() => s.payroll = v),
        ),
        Container(
          margin: const EdgeInsets.only(top: 8),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: EW.o(EW.primary, 0.10),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: EW.o(EW.primary, 0.20)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Estimated monthly expenses', style: EW.t(14, color: EW.fgMuted)),
              Text(formatDollars(totalExpenses.roundToDouble()),
                  style: EW.t(14, weight: FontWeight.w700, color: over ? EW.danger : EW.success)),
            ],
          ),
        ),
        OBTip(text: tip),
      ],
    );
  }
}

/// Step 1 — upload and review spreadsheet / financial document via backend parser,
/// with an option to apply extracted figures or skip importing data.
class ImportFinancialDataStep extends StatefulWidget {
  const ImportFinancialDataStep({
    super.key,
    required this.onBack,
    required this.onSkip,
    required this.onApplied,
    this.initialPayload,
  });

  final VoidCallback onBack, onSkip;
  final void Function(
          Map<String, dynamic> payload, ImportedFinancialSummary summary)
      onApplied;
  final Map<String, dynamic>? initialPayload;

  @override
  State<ImportFinancialDataStep> createState() =>
      _ImportFinancialDataStepState();
}

class _ImportFinancialDataStepState extends State<ImportFinancialDataStep> {
  static const _steps = [
    ('Upload', 'Select a .csv, .xlsx, .xls, .pdf, or .json file.'),
    ('Review', 'Preview detected columns and extracted revenue metrics.'),
    ('Apply', 'Apply figures straight to your setup sliders or skip ahead.'),
  ];

  bool _uploading = false;
  String? _error;
  Map<String, dynamic>? _payload;
  ImportedFinancialSummary? _summary;

  @override
  void initState() {
    super.initState();
    if (widget.initialPayload != null) {
      _payload = widget.initialPayload;
      _summary = ImportedFinancialSummary.fromPayload(widget.initialPayload!);
    }
  }

  Future<void> _pickAndUpload() async {
    if (_uploading) return;
    final pick = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['csv', 'xlsx', 'xls', 'pdf', 'json'],
    );
    if (pick.isEmpty) return;
    final file = pick.single;
    final bytes = await file.readAsBytes();
    if (bytes.isEmpty) {
      setState(() =>
          _error = 'Could not read this file. Please choose another file.');
      return;
    }

    setState(() {
      _uploading = true;
      _error = null;
    });

    try {
      final decoded = await uploadFinancialFile(file.name, bytes);
      final summary = ImportedFinancialSummary.fromPayload(decoded);
      if (!mounted) return;
      setState(() {
        _payload = decoded;
        _summary = summary;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Widget _buildPreviewCard(ImportedFinancialSummary s) {
    final visibleCols = s.columns.take(6).toList();
    final extraCols = s.columns.length - visibleCols.length;
    final sampleRows = s.previewRows.take(3).toList();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: EW.surface1,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: EW.o(EW.success, 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.check_circle_outline,
                  color: EW.success, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  s.fileName,
                  style: EW.t(13, weight: FontWeight.w700, color: EW.fg),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                '${s.rowCount} rows',
                style: EW.t(11, weight: FontWeight.w600, color: EW.success),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Detected: ${s.documentType.replaceAll('_', ' ')}',
            style: EW.t(11, color: EW.fgMuted),
          ),
          if (visibleCols.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final col in visibleCols)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: EW.surface2,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: EW.hair),
                    ),
                    child: Text(col, style: EW.t(10.5, color: EW.fg2)),
                  ),
                if (extraCols > 0)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Text('+$extraCols more',
                        style: EW.t(10.5, color: EW.fgMuted)),
                  ),
              ],
            ),
          ],
          if (s.hasForecastMetrics) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: EW.o(EW.primary, 0.08),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: EW.o(EW.primary, 0.22)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('EXTRACTED METRICS',
                      style: EW.t(9.5,
                          weight: FontWeight.w700,
                          color: EW.primary,
                          letterSpacing: 0.9)),
                  const SizedBox(height: 4),
                  Text(
                    [
                      if (s.startingRevenue != null)
                        'Revenue: ${formatDollars(s.startingRevenue!)}',
                      if (s.growthRatePercent != null)
                        'Growth: ${s.growthRatePercent!.toStringAsFixed(1)}%/mo',
                      if (s.expenseRatioPercent != null)
                        'Expense ratio: ${s.expenseRatioPercent!.toStringAsFixed(1)}%',
                    ].join('  •  '),
                    style: EW.t(11.5, weight: FontWeight.w600, color: EW.fg),
                  ),
                ],
              ),
            ),
          ],
          if (sampleRows.isNotEmpty && visibleCols.isNotEmpty) ...[
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final row in sampleRows)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        children: [
                          for (final col in visibleCols.take(4))
                            SizedBox(
                              width: 88,
                              child: Text(
                                '${row[col] ?? '—'}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: EW.t(10.5, color: EW.fgMuted),
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
          if (s.warnings.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              s.warnings.first,
              style: EW.t(10.5, color: EW.warning),
            ),
          ],
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: _uploading ? null : _pickAndUpload,
              icon: const Icon(Icons.upload_file, size: 15),
              label: Text(
                _uploading ? 'Uploading…' : 'Choose another file',
                style: EW.t(12, weight: FontWeight.w600, color: EW.primary),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final summary = _summary;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                        shape: BoxShape.circle, color: EW.primary),
                    child: Text('1',
                        style: EW.t(12,
                            weight: FontWeight.w800, color: EW.primaryFg)),
                  ),
                  const SizedBox(width: 8),
                  Text('STEP 1 OF 3',
                      style:
                          EW.t(12, color: EW.fgMuted, letterSpacing: 1.8)),
                ],
              ),
              const SizedBox(height: 6),
              Text('Import Financial Data',
                  style: EW.t(22, weight: FontWeight.w800, letterSpacing: -0.4)),
              const SizedBox(height: 4),
              Text(
                'Upload your spreadsheet or financial statement to preview data and pre-fill your forecast.',
                style: EW.t(13, color: EW.fgMuted),
              ),
            ],
          ),
        ),

        // How it works
        Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: const Color(0x0FCEB8F6),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: EW.w(0.13)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('HOW IT WORKS',
                  style: EW.t(10,
                      weight: FontWeight.w600,
                      color: EW.fgMuted,
                      letterSpacing: 1.8)),
              const SizedBox(height: 8),
              for (var i = 0; i < _steps.length; i++)
                Padding(
                  padding: EdgeInsets.only(bottom: i < _steps.length - 1 ? 6 : 0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        margin: const EdgeInsets.only(top: 2),
                        width: 16,
                        height: 16,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(
                            shape: BoxShape.circle, color: Color(0x26CEB8F6)),
                        child: Text('${i + 1}',
                            style: EW.t(9,
                                weight: FontWeight.w700, color: EW.primary)),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text.rich(TextSpan(children: [
                          TextSpan(
                              text: '${_steps[i].$1}: ',
                              style: EW.t(12,
                                  weight: FontWeight.w600, color: EW.primary)),
                          TextSpan(
                              text: _steps[i].$2,
                              style: EW.t(12, color: EW.fgMuted)),
                        ])),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),

        if (summary != null)
          _buildPreviewCard(summary)
        else
          Hoverable(
            onTap: _uploading ? null : _pickAndUpload,
            builder: (_, hovered) => Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
              decoration: BoxDecoration(
                color: hovered ? EW.surface2 : EW.surface1,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: hovered ? EW.primary : EW.hair, width: 1.5),
              ),
              child: Column(
                children: [
                  if (_uploading)
                    const SizedBox(
                      width: 26,
                      height: 26,
                      child: CircularProgressIndicator(strokeWidth: 2.5),
                    )
                  else
                    const Icon(Icons.upload_file,
                        size: 30, color: EW.primary),
                  const SizedBox(height: 10),
                  Text(
                    _uploading
                        ? 'Uploading & parsing file…'
                        : 'Click to browse & upload file',
                    style: EW.t(14, weight: FontWeight.w600, color: EW.fg),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '.csv, .xlsx, .xls, .pdf, or .json',
                    style: EW.t(12, color: EW.fgMuted),
                  ),
                ],
              ),
            ),
          ),

        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              _error!,
              style: EW.t(12, color: EW.danger),
            ),
          ),

        if (summary != null && _payload != null)
          OBNavRow(
            onBack: widget.onBack,
            onNext: () => widget.onApplied(_payload!, summary),
            nextLabel: 'Apply & Continue →',
          )
        else
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              runAlignment: WrapAlignment.center,
              spacing: 10,
              runSpacing: 10,
              children: [
                OutlineNavButton(label: '← Back', onTap: widget.onBack),
                OutlineNavButton(
                    label: 'Skip importing data', onTap: widget.onSkip),
              ],
            ),
          ),
        if (summary != null)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Align(
              alignment: Alignment.centerRight,
              child: InkWell(
                onTap: widget.onSkip,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text(
                    'Or skip importing data →',
                    style: EW.t(12, color: EW.fgMuted),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
