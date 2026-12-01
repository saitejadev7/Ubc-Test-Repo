import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/format.dart';
import '../core/glass.dart';
import '../core/theme.dart';
import 'breakeven_bar.dart';
import 'metric_card.dart';
import 'monthly_table.dart';
import 'projection_calc.dart';
import 'projection_chart.dart';
import 'projection_store.dart';

class OutputPanel extends StatefulWidget {
  const OutputPanel({super.key, required this.activeTab});
  final String activeTab;
  @override
  State<OutputPanel> createState() => _OutputPanelState();
}

class _OutputPanelState extends State<OutputPanel> {
  bool _uploading = false;
  String? _uploadMessage;
  Map<String, dynamic>? _uploaded;

  Future<void> _upload() async {
    final store = context.read<ProjectionStore>();
    final pick = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['csv', 'xlsx', 'xls', 'pdf', 'json']);
    if (pick.isEmpty) return;
    final file = pick.single;
    final bytes = await file.readAsBytes();
    if (bytes.isEmpty) {
      setState(() =>
          _uploadMessage = 'Could not read this file. Please choose it again.');
      return;
    }
    setState(() {
      _uploading = true;
      _uploadMessage = null;
    });
    try {
      final decoded = await uploadFinancialFile(file.name, bytes);
      store.setUploadedDataset(decoded);
      if (!mounted) return;
      setState(() {
        _uploaded = decoded;
        _uploadMessage = 'Imported ${file.name} successfully.';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _uploadMessage =
          'Could not import file: ${e.toString().replaceFirst('Exception: ', '')}');
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Widget _title(String s) => Text(s,
      style: EW.t(12,
          weight: FontWeight.w700, color: EW.fgMuted, letterSpacing: .8));
  Widget _panel(Widget child) => Container(
      padding: const EdgeInsets.all(14),
      decoration: panelDecoration(),
      child: child);
  Widget _line(String label, String value, {Color? color}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(children: [
        Expanded(child: Text(label, style: EW.t(12, color: EW.fgMuted))),
        Text(value,
            style: EW.t(12, weight: FontWeight.w700, color: color ?? EW.fg))
      ]));

  @override
  Widget build(BuildContext context) {
    final s = context.watch<ProjectionStore>();
    final rows = calcMonthlyData(s.inputs);
    final arr = calcARR(s.inputs);
    final breakeven = calcBreakeven(s.inputs);
    final last = rows.isEmpty ? null : rows.last;
    final tab = widget.activeTab;
    if (tab == 'documents' || tab == 'your-data') return _dataView(tab);

    if (tab == 'pl') {
      // React-style P&L statement: financial line items as rows and
      // forecast months as columns. Horizontal scrolling preserves the table
      // structure on narrower screens.
      final tableRows = <({
        String label,
        List<String> values,
        Color? color,
        bool section,
        bool italic
      })>[];
      String money(double value) => formatCurrency(value);
      List<String> valuesFor(double Function(dynamic row) value) =>
          rows.map((r) => money(value(r))).toList();

      tableRows.add((
        label: 'REVENUE',
        values: List<String>.filled(rows.length, ''),
        color: null,
        section: true,
        italic: false
      ));
      tableRows.add((
        label: 'Total Revenue',
        values: valuesFor((r) => r.revenue),
        color: EW.fg,
        section: false,
        italic: false
      ));
      tableRows.add((
        label: 'Cost of Goods Sold',
        values: valuesFor((r) => r.revenue * s.cogsPercent / 100),
        color: EW.cError,
        section: false,
        italic: false
      ));
      tableRows.add((
        label: 'Gross Profit',
        values: valuesFor((r) => r.revenue * (1 - s.cogsPercent / 100)),
        color: EW.cSuccess,
        section: false,
        italic: false
      ));
      tableRows.add((
        label: 'Gross Margin %',
        values: rows
            .map((r) => '${(100 - s.cogsPercent).toStringAsFixed(2)}%')
            .toList(),
        color: EW.cSuccess,
        section: false,
        italic: true
      ));
      tableRows.add((
        label: 'OPERATING EXPENSES',
        values: List<String>.filled(rows.length, ''),
        color: null,
        section: true,
        italic: false
      ));
      tableRows.add((
        label: 'Marketing Spend',
        values: List<String>.filled(rows.length, money(s.marketingSpend)),
        color: EW.fgMuted,
        section: false,
        italic: false
      ));
      tableRows.add((
        label: 'Payroll / Fixed Costs',
        values: List<String>.filled(rows.length, money(s.payroll)),
        color: EW.fgMuted,
        section: false,
        italic: false
      ));
      tableRows.add((
        label: 'Total Operating Expenses',
        values: List<String>.filled(
            rows.length, money(s.marketingSpend + s.payroll)),
        color: EW.fg,
        section: false,
        italic: false
      ));
      tableRows.add((
        label: 'Net Profit / Loss',
        values: valuesFor((r) => r.netProfit),
        color: null,
        section: false,
        italic: false
      ));

      Widget cell(String text,
          {bool header = false,
          bool label = false,
          Color? color,
          bool section = false,
          bool italic = false}) {
        return Container(
          alignment: label ? Alignment.centerLeft : Alignment.centerRight,
          padding: EdgeInsets.symmetric(
              horizontal: label ? 10 : 8, vertical: section ? 7 : 8),
          decoration: BoxDecoration(
            color: section
                ? EW.w(0.045)
                : header
                    ? const Color(0xFFF0EDFF)
                    : null,
            border: Border(bottom: BorderSide(color: EW.o(EW.hair, .65))),
          ),
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: label ? TextAlign.left : TextAlign.right,
            style: header
                ? EW.t(10.5,
                    weight: FontWeight.w700, color: const Color(0xFF9C93B9))
                : EW.t(section ? 10 : 11.5,
                    weight: section ||
                            text == 'Net Profit / Loss' ||
                            text == 'Total Revenue'
                        ? FontWeight.w700
                        : FontWeight.w500,
                    color: section ? EW.fgMuted : (color ?? EW.fg),
                    letterSpacing: section ? .65 : 0),
          ),
        );
      }

      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _title(
              'PROFIT & LOSS STATEMENT — ${s.forecastMonths}-MONTH FORECAST'),
          const SizedBox(height: 12),
          _panel(
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            LayoutBuilder(builder: (context, constraints) {
              final labelWidth = constraints.maxWidth < 500 ? 150.0 : 190.0;
              const monthWidth = 112.0;
              final totalWidth = labelWidth + monthWidth * rows.length;
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                    width: totalWidth,
                    child: Column(children: [
                      Row(children: [
                        SizedBox(
                            width: labelWidth,
                            child:
                                cell('LINE ITEM', header: true, label: true)),
                        for (final r in rows)
                          SizedBox(
                              width: monthWidth,
                              child: cell('M${r.month}', header: true)),
                      ]),
                      for (final row in tableRows)
                        Row(children: [
                          SizedBox(
                              width: labelWidth,
                              child: cell(row.label,
                                  label: true,
                                  section: row.section,
                                  color: row.color,
                                  italic: row.italic)),
                          for (var i = 0; i < rows.length; i++)
                            SizedBox(
                                width: monthWidth,
                                child: cell(row.values[i],
                                    section: row.section,
                                    color: row.label == 'Net Profit / Loss'
                                        ? (rows[i].netProfit >= 0
                                            ? EW.cSuccess
                                            : EW.cError)
                                        : row.color,
                                    italic: row.italic)),
                        ]),
                    ])),
              );
            }),
          ])),
          const SizedBox(height: 10),
          Text(
              'Scroll horizontally to view all ${s.forecastMonths} forecast months.',
              style: EW.t(10.5, color: EW.fgMuted)),
        ]),
      );
    }
    if (tab == 'runway') {
      var cumulative = 0.0;
      final trajectory = rows.map((r) {
        cumulative += r.netProfit;
        return (month: r.month, value: cumulative);
      }).toList();
      final maxAbs = trajectory.fold<double>(
          1, (m, r) => r.value.abs() > m ? r.value.abs() : m);
      return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            _title('CUMULATIVE NET PROFIT TRAJECTORY'),
            const SizedBox(height: 8),
            Wrap(spacing: 10, runSpacing: 10, children: [
              for (final item in trajectory)
                Container(
                  width: 86,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                  decoration: BoxDecoration(
                      color: item.value >= 0
                          ? Color.lerp(const Color(0xFF201A35), EW.cSuccess,
                              (item.value.abs() / maxAbs).clamp(0.08, .48))
                          : Color.lerp(const Color(0xFF201A35), EW.cError,
                              (item.value.abs() / maxAbs).clamp(0.08, .48)),
                      border: Border.all(
                          color: item.value >= 0
                              ? EW.o(EW.cSuccess, .35)
                              : EW.o(EW.cError, .35)),
                      borderRadius: BorderRadius.circular(9)),
                  child: Column(children: [
                    Text('M${item.month}', style: EW.t(10, color: EW.fgMuted)),
                    const SizedBox(height: 5),
                    Text(formatCurrency(item.value),
                        style: EW.t(12,
                            weight: FontWeight.w700,
                            color: item.value >= 0 ? EW.cSuccess : EW.cError))
                  ]),
                )
            ]),
            const SizedBox(height: 18),
            _panel(
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Break-even Analysis', style: EW.t(13, color: EW.fgMuted)),
              const SizedBox(height: 8),
              Text(
                  breakeven == null
                      ? '> ${s.forecastMonths} months'
                      : 'Month $breakeven',
                  style: EW.t(26,
                      weight: FontWeight.w700,
                      color: breakeven == null ? EW.cError : EW.cSuccess)),
              const SizedBox(height: 5),
              Text(
                  breakeven == null
                      ? 'Break-even is not reached within the forecast horizon.'
                      : 'You reach break-even ${breakeven <= 3 ? 'very early' : breakeven <= 6 ? 'early' : 'within'} in your forecast window.',
                  style: EW.t(12, color: EW.fgMuted)),
            ])),
          ]));
    }

    if (tab == 'summary') return _summaryView(s, rows, arr, breakeven, last);

    if (tab == 'scenarios') {
      return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text('Scenario Analysis', style: EW.t(20, weight: FontWeight.w700)),
            const SizedBox(height: 14),
            for (final item in [
              ('Bear', 3.0, 7.0, 30.0, 2000.0, 35000.0),
              ('Base', 8.0, 3.0, 22.0, 4000.0, 35000.0),
              ('Bull', 18.0, 1.5, 18.0, 8000.0, 35000.0)
            ]) ...[
              _panel(Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _title('${item.$1.toUpperCase()} CASE'),
                    const SizedBox(height: 8),
                    _line(
                        'Monthly growth / churn', '${item.$2}% / ${item.$3}%'),
                    _line(
                        'Final-month revenue',
                        formatCurrency(calcMonthlyData(ProjectionInputs(
                                growthRate: item.$2,
                                startingMRR: s.startingMRR,
                                churnRate: item.$3,
                                cogsPercent: item.$4,
                                marketingSpend: item.$5,
                                payroll: item.$6,
                                forecastMonths: s.forecastMonths))
                            .last
                            .revenue)),
                    _line(
                        'Final-month net profit',
                        formatCurrency(calcMonthlyData(ProjectionInputs(
                                growthRate: item.$2,
                                startingMRR: s.startingMRR,
                                churnRate: item.$3,
                                cogsPercent: item.$4,
                                marketingSpend: item.$5,
                                payroll: item.$6,
                                forecastMonths: s.forecastMonths))
                            .last
                            .netProfit))
                  ])),
              const SizedBox(height: 10)
            ]
          ]));
    }

    if (tab == 'sensitivity') {
      return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text('Sensitivity Analysis',
                style: EW.t(20, weight: FontWeight.w700)),
            const SizedBox(height: 14),
            _panel(Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _title('FINAL-MONTH NET PROFIT BY GROWTH RATE'),
                  const SizedBox(height: 8),
                  for (final g in [
                    s.growthRate - 5,
                    s.growthRate - 2,
                    s.growthRate,
                    s.growthRate + 2,
                    s.growthRate + 5
                  ])
                    _line(
                        'Growth ${g.toStringAsFixed(1)}%',
                        formatCurrency(calcMonthlyData(ProjectionInputs(
                                growthRate: g,
                                startingMRR: s.startingMRR,
                                churnRate: s.churnRate,
                                cogsPercent: s.cogsPercent,
                                marketingSpend: s.marketingSpend,
                                payroll: s.payroll,
                                forecastMonths: s.forecastMonths))
                            .last
                            .netProfit))
                ])),
            const SizedBox(height: 10),
            Text(
                'Illustrative sensitivity using the same forecast formula and changing only monthly growth.',
                style: EW.t(11, color: EW.fgMuted))
          ]));
    }

    if (tab == 'valuation') {
      final annualRevenue = arr;
      final annualProfit = (last?.netProfit ?? 0) * 12;
      return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text('Valuation Estimates',
                style: EW.t(20, weight: FontWeight.w700)),
            const SizedBox(height: 14),
            _panel(Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _title('ILLUSTRATIVE REVENUE MULTIPLES'),
                  const SizedBox(height: 8),
                  _line('1× annualized revenue', formatCurrency(annualRevenue)),
                  _line('3× annualized revenue',
                      formatCurrency(annualRevenue * 3)),
                  _line('5× annualized revenue',
                      formatCurrency(annualRevenue * 5)),
                  const Divider(color: EW.hair),
                  _line('Annualized final-month profit',
                      formatCurrency(annualProfit))
                ])),
            const SizedBox(height: 10),
            Text(
                'These are simple revenue-multiple scenarios, not a formal company valuation or investment advice.',
                style: EW.t(11, color: EW.fgMuted))
          ]));
    }

    final breakevenLabel =
        breakeven != null ? 'Month $breakeven' : '> ${s.forecastMonths} mo';
    final np = last?.netProfit ?? 0;
    final metrics = [
      MetricCard(
          label: 'Projected ARR',
          value: formatCurrency(arr),
          subtext: 'Annualized final-month revenue'),
      MetricCard(
          label: 'Net Profit (Month ${s.forecastMonths})',
          value: formatCurrency(np),
          subtext: np >= 0 ? 'Profitable' : 'Loss',
          valueColor: np >= 0 ? EW.cSuccess : EW.cError),
      MetricCard(
          label: 'Break-even Month',
          value: breakevenLabel,
          subtext: breakeven == null ? 'Outside horizon' : 'Within forecast',
          valueColor: breakeven != null ? EW.primary : EW.cError),
    ];
    return SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          LayoutBuilder(builder: (context, constraints) {
            if (constraints.maxWidth < 600) {
              return Column(children: [
                for (final metric in metrics)
                  Padding(
                      padding: const EdgeInsets.only(bottom: 10), child: metric)
              ]);
            }
            return IntrinsicHeight(
                child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                  for (var index = 0; index < metrics.length; index++) ...[
                    if (index > 0) const SizedBox(width: 10),
                    Expanded(child: metrics[index])
                  ]
                ]));
          }),
          const SizedBox(height: 14),
          _panel(BreakevenBar(
              breakevenMonth: breakeven, forecastMonths: s.forecastMonths)),
          const SizedBox(height: 14),
          _panel(
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Flexible(
                  child: _title(s.apiData != null
                      ? 'HISTORICAL + PROPHET BASELINE + YOUR FORECAST'
                      : 'REVENUE VS EXPENSES VS NET PROFIT')),
              if (s.apiLoading)
                Text('updating…', style: EW.t(10, color: EW.fgMuted))
            ]),
            const SizedBox(height: 10),
            ProjectionChart(
                data: rows,
                historical: s.apiData?.historical,
                prophetForecast: s.apiData?.prophetForecast,
                sliderForecast: s.apiData?.sliderForecast),
            if (s.apiError != null)
              Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text('Forecast API unavailable: ${s.apiError}',
                      style: EW.t(11, color: EW.cError)))
          ])),
          const SizedBox(height: 24),
          _panel(
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            _title('MONTHLY P&L BREAKDOWN'),
            MonthlyTable(data: rows, forecastMonths: s.forecastMonths)
          ]))
        ]));
  }

  Widget _summaryView(ProjectionStore s, List<MonthRow> rows, double arr,
      int? breakeven, MonthRow? last) {
    return _SummaryContent(
      inputs: s.inputs,
      rows: rows,
      arr: arr,
      breakeven: breakeven,
      last: last,
      panel: _panel,
      title: _title,
    );
  }

  Widget _dataView(String tab) {
    final store = context.watch<ProjectionStore>();
    final activeUpload = _uploaded ?? store.uploadedDataset;
    final summary = activeUpload != null
        ? ImportedFinancialSummary.fromPayload(activeUpload)
        : null;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(tab == 'documents' ? 'Documents' : 'Your Financial Data',
            style: EW.t(20, weight: FontWeight.w700)),
        const SizedBox(height: 8),
        Text(
            tab == 'documents'
                ? 'Import a supported financial document for backend parsing and review.'
                : 'Upload a financial data file (.csv, .xlsx, .xls, .pdf, .json) to parse and apply to your forecast.',
            style: EW.t(12, color: EW.fgMuted)),
        const SizedBox(height: 16),
        _panel(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Icon(Icons.upload_file, size: 30, color: EW.primary),
          const SizedBox(height: 10),
          Text('Import financial data',
              style: EW.t(14, weight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text(
              'Supported formats: CSV, Excel (.xlsx/.xls), PDF tables & summaries, and JSON.',
              style: EW.t(11, color: EW.fgMuted)),
          const SizedBox(height: 14),
          ElevatedButton.icon(
              onPressed: _uploading ? null : _upload,
              icon: _uploading
                  ? const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.upload, size: 16),
              label: Text(_uploading ? 'Importing…' : 'Choose file to import')),
          if (_uploadMessage != null)
            Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(_uploadMessage!,
                    style: EW.t(12,
                        color: _uploadMessage!.startsWith('Could not')
                            ? EW.cError
                            : EW.cSuccess))),
          if (summary != null && activeUpload != null) ...[
            const Divider(color: EW.hair),
            _title('PARSED DATASET SUMMARY'),
            const SizedBox(height: 8),
            Text(
              '${summary.fileName}  •  ${summary.rowCount} rows  •  ${summary.documentType.replaceAll('_', ' ')}',
              style: EW.t(12, weight: FontWeight.w600, color: EW.fg),
            ),
            if (summary.columns.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                'Columns: ${summary.columns.join(', ')}',
                style: EW.t(11, color: EW.fgMuted),
              ),
            ],
            if (summary.hasForecastMetrics) ...[
              const SizedBox(height: 10),
              Text(
                [
                  if (summary.startingRevenue != null)
                    'Revenue: ${formatCurrency(summary.startingRevenue!)}',
                  if (summary.growthRatePercent != null)
                    'Growth: ${summary.growthRatePercent!.toStringAsFixed(1)}%/mo',
                  if (summary.expenseRatioPercent != null)
                    'Expenses: ${summary.expenseRatioPercent!.toStringAsFixed(1)}%',
                ].join('  •  '),
                style: EW.t(11.5, weight: FontWeight.w600, color: EW.primary),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () {
                  store.applyImportedSummary(summary);
                  setState(() => _uploadMessage =
                      'Applied imported metrics to your projection.');
                },
                icon: const Icon(Icons.auto_graph, size: 15),
                label: const Text('Apply metrics to projection'),
              ),
            ],
            const SizedBox(height: 12),
            _title('BACKEND RESPONSE'),
            const SizedBox(height: 8),
            SelectableText(
                const JsonEncoder.withIndent('  ').convert(activeUpload),
                style: EW.t(11, color: EW.fg2)),
          ],
        ])),
      ]));
  }
}

class _SummaryContent extends StatefulWidget {
  const _SummaryContent(
      {required this.inputs,
      required this.rows,
      required this.arr,
      required this.breakeven,
      required this.last,
      required this.panel,
      required this.title});
  final ProjectionInputs inputs;
  final List<MonthRow> rows;
  final double arr;
  final int? breakeven;
  final MonthRow? last;
  final Widget Function(Widget) panel;
  final Widget Function(String) title;
  @override
  State<_SummaryContent> createState() => _SummaryContentState();
}

class _SummaryContentState extends State<_SummaryContent> {
  static const _notesKey = 'elly_feature1_summary_notes';
  final _controller = TextEditingController();
  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  Future<void> _loadNotes() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      _controller.text = prefs.getString(_notesKey) ?? '';
      setState(() {});
    }
  }

  Future<void> _saveNotes(String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_notesKey, value);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final i = widget.inputs;
    final last = widget.last;
    final avgMargin = i.cogsPercent <= 100 ? 100 - i.cogsPercent : 0.0;
    final scenario = context.watch<ProjectionStore>().activeScenario.name;
    final scenarioLabel = scenario[0].toUpperCase() + scenario.substring(1);
    final paragraph =
        '${widget.breakeven != null ? 'Based on your $scenarioLabel scenario, the business is projected to reach break-even in Month ${widget.breakeven} with a final ARR of ${formatCurrency(widget.arr)}.' : 'Under the $scenarioLabel scenario, break-even is not achieved within the ${i.forecastMonths}-month window; the projected ARR is ${formatCurrency(widget.arr)}.'} Gross margins are ${avgMargin > 65 ? 'strong' : avgMargin > 45 ? 'healthy' : avgMargin > 25 ? 'moderate' : 'thin'} at an average of ${avgMargin.toStringAsFixed(1)}%. ${i.churnRate > i.growthRate ? 'Churn (${i.churnRate}%) is outpacing growth (${i.growthRate}%), so net MRR is declining and should be addressed.' : (last?.netProfit ?? 0) >= 0 ? 'The business ends the forecast period in profit at Month ${i.forecastMonths}, with churn at ${i.churnRate}%.' : 'The business is still running a monthly deficit of ${formatCurrency((last?.netProfit ?? 0).abs())} at Month ${i.forecastMonths}; reducing fixed costs or accelerating growth would improve the trajectory.'}';
    return SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          LayoutBuilder(builder: (context, constraints) {
            final autoUpdate = Text('Auto-updates with sliders',
                style: EW.t(10, color: EW.fgMuted));
            if (constraints.maxWidth < 360) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  widget.title('AI-GENERATED SUMMARY'),
                  const SizedBox(height: 4),
                  autoUpdate,
                ],
              );
            }
            return Row(children: [
              widget.title('AI-GENERATED SUMMARY'),
              const SizedBox(width: 8),
              autoUpdate,
            ]);
          }),
          widget.panel(
              Text(paragraph, style: EW.t(13, color: EW.fg2, height: 1.7))),
          const SizedBox(height: 18),
          widget.title('YOUR NOTES'),
          Container(
              decoration: panelDecoration(),
              padding: const EdgeInsets.all(14),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                        controller: _controller,
                        minLines: 5,
                        maxLines: 8,
                        maxLength: 1000,
                        onChanged: _saveNotes,
                        style: EW.t(13, color: EW.fg),
                        decoration: InputDecoration(
                            border: InputBorder.none,
                            hintText:
                                'Add your own assumptions, context, or comments about this projection…',
                            hintStyle: EW.t(13, color: EW.fgMuted),
                            counterStyle: EW.t(10, color: EW.fgMuted))),
                  ])),
        ]));
  }
}
