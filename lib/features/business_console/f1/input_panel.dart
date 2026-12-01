import 'dart:math' as math;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/format.dart';
import '../core/glass.dart';
import '../core/onboarding_primitives.dart';
import '../core/theme.dart';
import 'projection_store.dart';
import 'scenario_pills.dart';

enum SectorId { revenue, cost, profitability, cashflow }

const sectorList = [
  (SectorId.revenue, 'Revenue Analysis'),
  (SectorId.cost, 'Cost Analysis'),
  (SectorId.profitability, 'Profitability Analysis'),
  (SectorId.cashflow, 'Cash Flow Analysis'),
];

String sectorLabel(SectorId id) => sectorList.firstWhere((s) => s.$1 == id).$2;

class _SliderRow extends StatelessWidget {
  const _SliderRow({
    required this.label,
    required this.min,
    required this.max,
    required this.step,
    required this.value,
    required this.onChanged,
    required this.formatValue,
  });
  final String label;
  final double min, max, step, value;
  final void Function(double) onChanged;
  final String Function(double) formatValue;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: EW.t(12, color: EW.fgMuted),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  constraints:
                      const BoxConstraints(minWidth: 48, maxWidth: 110),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: EW.o(EW.primary, 0.10),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: EW.o(EW.primary, 0.25)),
                  ),
                  child: Text(formatValue(value),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: EW.t(11.5,
                          weight: FontWeight.w600, color: EW.primary)),
                ),
              ],
            ),
            const SizedBox(height: 6),
            EWSliderTrack(
              value: value.clamp(min, max).toDouble(),
              min: min,
              max: max,
              divisions: ((max - min) / step).round(),
              onChanged: onChanged,
            ),
          ],
        ),
      );
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 4, bottom: 10),
        child: Text(text.toUpperCase(),
            style: EW.t(10,
                weight: FontWeight.w600, color: EW.fgMuted, letterSpacing: 1)),
      );
}

class InputPanel extends StatefulWidget {
  const InputPanel({
    super.key,
    required this.onSensitivityClick,
    required this.activeSector,
    required this.setActiveSector,
    this.width = 300,
  });
  final VoidCallback onSensitivityClick;
  final SectorId? activeSector;
  final void Function(SectorId?) setActiveSector;
  final double? width;

  @override
  State<InputPanel> createState() => _InputPanelState();
}

class _InputPanelState extends State<InputPanel> {
  bool _saving = false;
  bool _importing = false;
  final _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _importData(ProjectionStore s) async {
    if (_importing) return;
    final pick = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['csv', 'xlsx', 'xls', 'pdf', 'json'],
    );
    if (pick.isEmpty) return;
    final file = pick.single;
    final bytes = await file.readAsBytes();
    if (bytes.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          const SnackBar(content: Text('Could not read the selected file.')),
        );
      }
      return;
    }

    setState(() => _importing = true);
    try {
      final payload = await uploadFinancialFile(file.name, bytes);
      s.setUploadedDataset(payload);
      final summary = ImportedFinancialSummary.fromPayload(payload);
      if (summary.hasForecastMetrics) {
        s.applyImportedSummary(summary);
      } else {
        s.setActiveTab('your-data');
      }
      if (!mounted) return;
      final msg = summary.hasForecastMetrics
          ? 'Imported ${file.name} (${summary.rowCount} rows) and applied metrics.'
          : 'Imported ${file.name} (${summary.rowCount} rows) — review in Your Data.';
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(content: Text(msg)),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(
          content: Text(
              'Import failed: ${e.toString().replaceFirst('Exception: ', '')}'),
        ),
      );
    } finally {
      if (mounted) setState(() => _importing = false);
    }
  }

  void _save(ProjectionStore s) {
    final n = _name.text.trim();
    if (n.isEmpty) return;
    s.saveCustomScenario(n);
    setState(() => _saving = false);
    s.setActiveTab('scenarios');
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<ProjectionStore>();
    final active = widget.activeSector != null;

    final sectorButton = PopupMenuButton<SectorId>(
      tooltip: '',
      offset: const Offset(0, 46),
      color: EW.bgRaise,
      onSelected: (id) {
        widget.setActiveSector(id);
        s.setActiveTab('projection');
      },
      itemBuilder: (_) => [
        PopupMenuItem<SectorId>(
            enabled: false,
            height: 28,
            child: Text('ANALYSIS',
                style: EW.t(9.5,
                    weight: FontWeight.w600,
                    color: EW.fgMuted,
                    letterSpacing: 1.5))),
        for (final (id, label) in sectorList)
          PopupMenuItem<SectorId>(
            value: id,
            height: 38,
            child: Text(label,
                style: EW.t(12,
                    weight: widget.activeSector == id
                        ? FontWeight.w600
                        : FontWeight.w400,
                    color:
                        widget.activeSector == id ? EW.primary : EW.fgMuted)),
          ),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: active ? EW.o(EW.primary, 0.4) : EW.hair),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                  active
                      ? sectorLabel(widget.activeSector!)
                      : 'Financial Sectors',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: EW.t(12.5,
                      weight: FontWeight.w600,
                      color: active ? EW.primary : EW.fgMuted,
                      letterSpacing: 0.25)),
            ),
            const SizedBox(width: 8),
            Text('▼',
                style: EW.t(10,
                    color: EW.o(active ? EW.primary : EW.fgMuted, 0.6))),
          ],
        ),
      ),
    );

    return Container(
      width: widget.width,
      decoration: const BoxDecoration(
        color: EW.surface1,
        border: Border(right: BorderSide(color: EW.hair)),
      ),
      child: LayoutBuilder(
        builder: (context, c) => SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
          child: ConstrainedBox(
            constraints: BoxConstraints(
                minHeight: (c.maxHeight - 32).clamp(0, double.infinity)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                sectorButton,
                const SizedBox(height: 16),

                // Import button
                Hoverable(
                  onTap: _importing ? null : () => _importData(s),
                  builder: (_, h) => AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: h ? EW.o(EW.primary, 0.10) : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                      border:
                          Border.all(color: EW.o(EW.primary, h ? 0.60 : 0.35)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (_importing)
                          const SizedBox(
                            width: 13,
                            height: 13,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        else
                          Text('↑', style: EW.t(13, color: EW.primary)),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                              _importing
                                  ? 'Importing Data…'
                                  : 'Import Financial Data',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: EW.t(12.5,
                                  weight: FontWeight.w600,
                                  color: EW.primary,
                                  letterSpacing: 0.25)),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                const _SectionLabel('Scenario Preset'),
                const Align(
                    alignment: Alignment.centerLeft, child: ScenarioPills()),
                const SizedBox(height: 16),

                const _SectionLabel('Revenue Drivers'),
                _SliderRow(
                    label: 'Monthly Growth Rate',
                    min: 0,
                    max: 30,
                    step: 1,
                    value: s.growthRate,
                    onChanged: s.setGrowthRate,
                    formatValue: (v) => '${num0(v)}%'),
                _SliderRow(
                    label: 'Starting MRR',
                    min: 500,
                    max: math.max(
                        100000.0, (s.startingMRR / 10000).ceil() * 10000.0),
                    step: 500,
                    value: s.startingMRR,
                    onChanged: s.setStartingMRR,
                    formatValue: formatCurrency),
                _SliderRow(
                    label: 'Churn Rate',
                    min: 0,
                    max: 15,
                    step: 0.5,
                    value: s.churnRate,
                    onChanged: s.setChurnRate,
                    formatValue: (v) => '${num0(v)}%'),
                const SizedBox(height: 6),

                const _SectionLabel('Cost Drivers'),
                _SliderRow(
                    label: 'COGS %',
                    min: 5,
                    max: 60,
                    step: 1,
                    value: s.cogsPercent,
                    onChanged: s.setCogsPercent,
                    formatValue: (v) => '${num0(v)}%'),
                _SliderRow(
                    label: 'Marketing Spend',
                    min: 500,
                    max: 30000,
                    step: 500,
                    value: s.marketingSpend,
                    onChanged: s.setMarketingSpend,
                    formatValue: formatCurrency),
                _SliderRow(
                    label: 'Payroll',
                    min: 5000,
                    max: 150000,
                    step: 5000,
                    value: s.payroll,
                    onChanged: s.setPayroll,
                    formatValue: formatCurrency),
                const SizedBox(height: 6),

                const _SectionLabel('Time Horizon'),
                _SliderRow(
                    label: 'Forecast Period',
                    min: 3,
                    max: 24,
                    step: 1,
                    value: s.forecastMonths.toDouble(),
                    onChanged: (v) => s.setForecastMonths(v.round()),
                    formatValue: (v) => '${v.round()} mo'),

                const SizedBox(height: 16),
                if (s.activeScenario == ScenarioPreset.custom) ...[
                  if (!_saving)
                    Hoverable(
                      onTap: () => setState(() {
                        _saving = true;
                        _name.clear();
                      }),
                      builder: (_, h) => AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color:
                              h ? EW.o(EW.primary, 0.10) : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                              color: EW.o(EW.primary, h ? 0.60 : 0.30)),
                        ),
                        child: Text('Save Scenario…',
                            style: EW.t(12.5,
                                weight: FontWeight.w600,
                                color: EW.primary,
                                letterSpacing: 0.4)),
                      ),
                    )
                  else
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextField(
                          controller: _name,
                          autofocus: true,
                          onChanged: (_) => setState(() {}),
                          onSubmitted: (_) => _save(s),
                          style: EW.t(13),
                          cursorColor: EW.primary,
                          decoration: InputDecoration(
                            hintText: 'Scenario name',
                            hintStyle: EW.t(13, color: EW.fgFaint),
                            isDense: true,
                            filled: true,
                            fillColor: EW.w(0.06),
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 8),
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(6),
                                borderSide:
                                    BorderSide(color: EW.o(EW.primary, 0.4))),
                            enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(6),
                                borderSide:
                                    BorderSide(color: EW.o(EW.primary, 0.4))),
                            focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(6),
                                borderSide:
                                    BorderSide(color: EW.o(EW.primary, 0.7))),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: Hoverable(
                                onTap: _name.text.trim().isEmpty
                                    ? null
                                    : () => _save(s),
                                builder: (_, __) => Container(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 8),
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: _name.text.trim().isEmpty
                                        ? EW.bgRaise
                                        : EW.primary,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text('Save',
                                      style: EW.t(12,
                                          weight: FontWeight.w600,
                                          color: _name.text.trim().isEmpty
                                              ? EW.fgMuted
                                              : EW.primaryFg)),
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Hoverable(
                              onTap: () => setState(() => _saving = false),
                              builder: (_, h) => Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 8),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                      color: h ? EW.fgMuted : EW.hair),
                                ),
                                child: Text('Cancel',
                                    style: EW.t(12, color: EW.fgMuted)),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  const SizedBox(height: 8),
                ],
                PrimaryButton(
                  label: 'Run Sensitivity Analysis',
                  onTap: widget.onSensitivityClick,
                  padding: const EdgeInsets.symmetric(vertical: 11),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
