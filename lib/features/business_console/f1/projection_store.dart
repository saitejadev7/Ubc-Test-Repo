import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../core/api.dart';
import '../core/prefs.dart';
import 'projection_calc.dart';

/// Shared multipart upload helper for F1 onboarding and Your Data tabs.
Future<Map<String, dynamic>> uploadFinancialFile(
    String filename, List<int> bytes) async {
  final req =
      http.MultipartRequest('POST', Uri.parse('$apiBase/upload-financial-data'));
  req.files
      .add(http.MultipartFile.fromBytes('file', bytes, filename: filename));
  final streamed = await req.send().timeout(const Duration(seconds: 90));
  final response = await http.Response.fromStream(streamed);
  final dynamic decoded =
      response.body.isNotEmpty ? jsonDecode(response.body) : <String, dynamic>{};
  if (response.statusCode < 200 || response.statusCode >= 300) {
    final detail = decoded is Map && decoded['detail'] != null
        ? decoded['detail'].toString()
        : response.body;
    throw Exception('Upload failed (${response.statusCode}): $detail');
  }
  if (decoded is Map<String, dynamic>) return decoded;
  throw Exception('Unexpected response format from upload parser.');
}

/// Structured summary extracted from `/upload-financial-data` responses.
class ImportedFinancialSummary {
  const ImportedFinancialSummary({
    required this.fileName,
    required this.documentType,
    required this.rowCount,
    required this.columns,
    required this.previewRows,
    required this.warnings,
    this.startingRevenue,
    this.growthRatePercent,
    this.expenseRatioPercent,
    this.forecastMonths,
  });

  final String fileName;
  final String documentType;
  final int rowCount;
  final List<String> columns;
  final List<Map<String, dynamic>> previewRows;
  final List<String> warnings;
  final double? startingRevenue;
  final double? growthRatePercent;
  final double? expenseRatioPercent;
  final int? forecastMonths;

  bool get hasForecastMetrics => startingRevenue != null;

  static double? _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    if (value == null) return null;
    final cleaned =
        value.toString().replaceAll(RegExp(r'[^0-9.\-]'), '').trim();
    return cleaned.isEmpty ? null : double.tryParse(cleaned);
  }

  factory ImportedFinancialSummary.fromPayload(Map<String, dynamic> payload) {
    final columns = ((payload['columns_detected'] as List?) ?? const [])
        .map((e) => e.toString())
        .toList();
    final warnings = ((payload['warnings'] as List?) ?? const [])
        .map((e) => e.toString())
        .toList();
    final previewRows = ((payload['preview_rows'] as List?) ?? const [])
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();

    final forecasting =
        ((payload['model_ready'] as Map?)?['forecasting'] as List?)
                ?.whereType<Map>()
                .map((e) => Map<String, dynamic>.from(e))
                .toList() ??
            const <Map<String, dynamic>>[];

    final revenues = <double>[];
    final expenseRatios = <double>[];

    final sourceRows = forecasting.isNotEmpty ? forecasting : previewRows;
    for (final row in sourceRows) {
      final rev = _toDouble(row['revenue'] ?? row['sales'] ?? row['amount']);
      final exp = _toDouble(row['expenses'] ?? row['expense'] ?? row['cost']);
      if (rev != null && rev > 0) {
        revenues.add(rev);
        if (exp != null && exp >= 0) {
          expenseRatios.add((exp / rev * 100).clamp(0.0, 80.0));
        }
      }
    }

    double? startingRevenue;
    double? growthRatePercent;
    if (revenues.isNotEmpty) {
      startingRevenue = revenues.last.roundToDouble();
      if (startingRevenue < 500) startingRevenue = 500;
      if (revenues.length >= 2) {
        final periodGrowths = <double>[];
        for (var i = 1; i < revenues.length; i++) {
          if (revenues[i - 1] > 0) {
            periodGrowths.add(((revenues[i] - revenues[i - 1]) / revenues[i - 1]) * 100);
          }
        }
        if (periodGrowths.isNotEmpty) {
          final avg = periodGrowths.reduce((a, b) => a + b) / periodGrowths.length;
          growthRatePercent = avg.clamp(0.0, 30.0);
        }
      }
    }

    double? expenseRatioPercent;
    if (expenseRatios.isNotEmpty) {
      expenseRatioPercent =
          expenseRatios.reduce((a, b) => a + b) / expenseRatios.length;
    }

    int? months;
    if (forecasting.length >= 3) {
      final snapped = (forecasting.length / 3).round() * 3;
      months = snapped.clamp(3, 36);
    }

    return ImportedFinancialSummary(
      fileName: (payload['file_name'] ?? 'Uploaded dataset').toString(),
      documentType: (payload['document_type'] ?? 'unknown').toString(),
      rowCount: (payload['row_count'] as num?)?.toInt() ?? previewRows.length,
      columns: columns,
      previewRows: previewRows,
      warnings: warnings,
      startingRevenue: startingRevenue,
      growthRatePercent: growthRatePercent,
      expenseRatioPercent: expenseRatioPercent,
      forecastMonths: months,
    );
  }
}

enum ScenarioPreset { bear, base, bull, custom }

enum AccountType { user, industry, government }

AccountType? accountTypeFromName(String? n) {
  for (final a in AccountType.values) {
    if (a.name == n) return a;
  }
  return null;
}

class SavedScenario {
  SavedScenario({
    required this.id,
    required this.name,
    required this.growthRate,
    required this.startingMRR,
    required this.churnRate,
    required this.cogsPercent,
    required this.marketingSpend,
    required this.payroll,
    required this.forecastMonths,
  });
  final String id, name;
  final double growthRate, startingMRR, churnRate, cogsPercent, marketingSpend, payroll;
  final int forecastMonths;

  Map<String, dynamic> toJson() => {
        'id': id, 'name': name, 'growthRate': growthRate, 'startingMRR': startingMRR,
        'churnRate': churnRate, 'cogsPercent': cogsPercent,
        'marketingSpend': marketingSpend, 'payroll': payroll,
        'forecastMonths': forecastMonths,
      };

  factory SavedScenario.fromJson(Map<String, dynamic> j) => SavedScenario(
        id: j['id'] as String,
        name: j['name'] as String,
        growthRate: (j['growthRate'] as num).toDouble(),
        startingMRR: (j['startingMRR'] as num).toDouble(),
        churnRate: (j['churnRate'] as num).toDouble(),
        cogsPercent: (j['cogsPercent'] as num).toDouble(),
        marketingSpend: (j['marketingSpend'] as num).toDouble(),
        payroll: (j['payroll'] as num).toDouble(),
        forecastMonths: (j['forecastMonths'] as num).toInt(),
      );
}

class CustomSnapshot {
  CustomSnapshot({
    required this.growthRate,
    required this.startingMRR,
    required this.churnRate,
    required this.cogsPercent,
    required this.marketingSpend,
    required this.payroll,
    required this.forecastMonths,
  });
  final double growthRate, startingMRR, churnRate, cogsPercent, marketingSpend, payroll;
  final int forecastMonths;

  Map<String, dynamic> toJson() => {
        'growthRate': growthRate, 'startingMRR': startingMRR, 'churnRate': churnRate,
        'cogsPercent': cogsPercent, 'marketingSpend': marketingSpend,
        'payroll': payroll, 'forecastMonths': forecastMonths,
      };

  factory CustomSnapshot.fromJson(Map<String, dynamic> j) => CustomSnapshot(
        growthRate: (j['growthRate'] as num).toDouble(),
        startingMRR: (j['startingMRR'] as num).toDouble(),
        churnRate: (j['churnRate'] as num).toDouble(),
        cogsPercent: (j['cogsPercent'] as num).toDouble(),
        marketingSpend: (j['marketingSpend'] as num).toDouble(),
        payroll: (j['payroll'] as num).toDouble(),
        forecastMonths: (j['forecastMonths'] as num).toInt(),
      );
}

// ── API payload types ─────────────────────────────────────────────────────────

class HistoricalPoint {
  HistoricalPoint(this.ds, this.revenue, this.expenses, this.profit);
  final String ds;
  final double revenue, expenses, profit;
  factory HistoricalPoint.fromJson(Map<String, dynamic> j) => HistoricalPoint(
        j['ds'].toString(),
        (j['revenue'] as num).toDouble(),
        (j['expenses'] as num).toDouble(),
        (j['profit'] as num).toDouble(),
      );
}

class ProphetPoint {
  ProphetPoint(this.ds, this.revenue, this.yhatLower, this.yhatUpper);
  final String ds;
  final double revenue, yhatLower, yhatUpper;
  factory ProphetPoint.fromJson(Map<String, dynamic> j) => ProphetPoint(
        j['ds'].toString(),
        (j['revenue'] as num).toDouble(),
        (j['yhat_lower'] as num).toDouble(),
        (j['yhat_upper'] as num).toDouble(),
      );
}

class SliderForecastPoint {
  SliderForecastPoint(this.ds, this.revenue, this.expenses, this.grossMargin, this.netProfit);
  final String ds;
  final double revenue, expenses, grossMargin, netProfit;
  factory SliderForecastPoint.fromJson(Map<String, dynamic> j) => SliderForecastPoint(
        j['ds'].toString(),
        (j['revenue'] as num).toDouble(),
        (j['expenses'] as num).toDouble(),
        (j['gross_margin'] as num).toDouble(),
        (j['net_profit'] as num).toDouble(),
      );
}

class ProphetApiData {
  ProphetApiData(this.historical, this.prophetForecast, this.sliderForecast, this.availableEntities);
  final List<HistoricalPoint> historical;
  final List<ProphetPoint> prophetForecast;
  final List<SliderForecastPoint> sliderForecast;
  final List<String> availableEntities;

  factory ProphetApiData.fromJson(Map<String, dynamic> j) {
    List<T> m<T>(String k, T Function(Map<String, dynamic>) f) =>
        ((j[k] as List?) ?? const [])
            .map((e) => f(e as Map<String, dynamic>))
            .toList();
    return ProphetApiData(
      m('historical', HistoricalPoint.fromJson),
      m('prophet_forecast', ProphetPoint.fromJson),
      m('slider_forecast', SliderForecastPoint.fromJson),
      ((j['available_entities'] as List?) ?? const []).map((e) => e.toString()).toList(),
    );
  }
}

// ── Store ─────────────────────────────────────────────────────────────────────

class _P {
  const _P(this.growthRate, this.startingMRR, this.churnRate, this.cogsPercent,
      this.marketingSpend, this.payroll);
  final double growthRate, startingMRR, churnRate, cogsPercent, marketingSpend, payroll;
}

const _presets = {
  ScenarioPreset.bear: _P(3, 18000, 7, 30, 2000, 35000),
  ScenarioPreset.base: _P(8, 18000, 3, 22, 4000, 35000),
  ScenarioPreset.bull: _P(18, 18000, 1.5, 18, 8000, 35000),
};

/// Port of `useProjectionStore` (Zustand + persist "ew-projection-store-v1").
class ProjectionStore extends ChangeNotifier {
  static const _key = 'ew-projection-store-v1';

  ProjectionStore() {
    _load();
  }

  AccountType? accountType;

  double growthRate = 8;
  double startingMRR = 18000;
  double churnRate = 3;
  double cogsPercent = 22;
  double marketingSpend = 4000;
  double payroll = 35000;
  int forecastMonths = 12;
  ScenarioPreset activeScenario = ScenarioPreset.base;
  String activeTab = 'projection';
  Map<String, int> scenarioCounts = {};
  int totalScenarioRuns = 0;
  List<SavedScenario> savedScenarios = [];
  CustomSnapshot? customSnapshot;

  // API state (not persisted)
  ProphetApiData? apiData;
  bool apiLoading = false;
  String? apiError;
  Map<String, dynamic>? uploadedDataset;

  ProjectionInputs get inputs => ProjectionInputs(
        growthRate: growthRate,
        startingMRR: startingMRR,
        churnRate: churnRate,
        cogsPercent: cogsPercent,
        marketingSpend: marketingSpend,
        payroll: payroll,
        forecastMonths: forecastMonths,
      );

  // ── mutations ──
  void _commit() {
    notifyListeners();
    _save();
  }

  void setAccountType(AccountType t) {
    accountType = t;
    _commit();
  }

  void setUploadedDataset(Map<String, dynamic>? payload) {
    uploadedDataset = payload;
    notifyListeners();
  }

  void applyImportedSummary(ImportedFinancialSummary summary) {
    if (summary.startingRevenue != null) {
      startingMRR = summary.startingRevenue!;
    }
    if (summary.growthRatePercent != null) {
      growthRate = summary.growthRatePercent!;
    }
    if (summary.expenseRatioPercent != null) {
      cogsPercent = summary.expenseRatioPercent!;
    }
    if (summary.forecastMonths != null) {
      forecastMonths = summary.forecastMonths!;
    }
    activeScenario = ScenarioPreset.custom;
    saveCustomSnapshot();
    fetchProphetForecast();
  }

  void setGrowthRate(double v) { growthRate = v; activeScenario = ScenarioPreset.custom; _commit(); }
  void setStartingMRR(double v) { startingMRR = v; activeScenario = ScenarioPreset.custom; _commit(); }
  void setChurnRate(double v) { churnRate = v; activeScenario = ScenarioPreset.custom; _commit(); }
  void setCogsPercent(double v) { cogsPercent = v; activeScenario = ScenarioPreset.custom; _commit(); }
  void setMarketingSpend(double v) { marketingSpend = v; activeScenario = ScenarioPreset.custom; _commit(); }
  void setPayroll(double v) { payroll = v; activeScenario = ScenarioPreset.custom; _commit(); }
  void setForecastMonths(int v) { forecastMonths = v; activeScenario = ScenarioPreset.custom; _commit(); }

  void recordScenarioRun(String scenario) {
    scenarioCounts = {...scenarioCounts, scenario: (scenarioCounts[scenario] ?? 0) + 1};
    totalScenarioRuns += 1;
    _commit();
  }

  void setActiveScenario(ScenarioPreset preset) {
    if (preset == ScenarioPreset.custom) {
      final s = customSnapshot;
      activeScenario = ScenarioPreset.custom;
      if (s != null) {
        growthRate = s.growthRate; startingMRR = s.startingMRR; churnRate = s.churnRate;
        cogsPercent = s.cogsPercent; marketingSpend = s.marketingSpend;
        payroll = s.payroll; forecastMonths = s.forecastMonths;
      }
      _commit();
      return;
    }
    final p = _presets[preset]!;
    growthRate = p.growthRate; startingMRR = p.startingMRR; churnRate = p.churnRate;
    cogsPercent = p.cogsPercent; marketingSpend = p.marketingSpend; payroll = p.payroll;
    activeScenario = preset;
    recordScenarioRun(preset.name);
  }

  void saveCustomSnapshot() {
    customSnapshot = CustomSnapshot(
      growthRate: growthRate, startingMRR: startingMRR, churnRate: churnRate,
      cogsPercent: cogsPercent, marketingSpend: marketingSpend,
      payroll: payroll, forecastMonths: forecastMonths,
    );
    _commit();
  }

  void setActiveTab(String tab) {
    activeTab = tab;
    _commit();
  }

  void saveCustomScenario(String name) {
    savedScenarios = [
      ...savedScenarios,
      SavedScenario(
        id: 'custom-${DateTime.now().millisecondsSinceEpoch}',
        name: name,
        growthRate: growthRate, startingMRR: startingMRR, churnRate: churnRate,
        cogsPercent: cogsPercent, marketingSpend: marketingSpend,
        payroll: payroll, forecastMonths: forecastMonths,
      ),
    ];
    _commit();
  }

  void deleteCustomScenario(String id) {
    savedScenarios = savedScenarios.where((s) => s.id != id).toList();
    _commit();
  }

  void loadCustomScenario(String id) {
    final idx = savedScenarios.indexWhere((s) => s.id == id);
    if (idx < 0) return;
    final sc = savedScenarios[idx];
    growthRate = sc.growthRate; startingMRR = sc.startingMRR; churnRate = sc.churnRate;
    cogsPercent = sc.cogsPercent; marketingSpend = sc.marketingSpend;
    payroll = sc.payroll; forecastMonths = sc.forecastMonths;
    activeScenario = ScenarioPreset.custom;
    recordScenarioRun(sc.name);
  }

  void reset() {
    accountType = null;
    growthRate = 8; startingMRR = 18000; churnRate = 3; cogsPercent = 22;
    marketingSpend = 4000; payroll = 35000; forecastMonths = 12;
    activeScenario = ScenarioPreset.base;
    activeTab = 'projection';
    scenarioCounts = {};
    totalScenarioRuns = 0;
    savedScenarios = [];
    customSnapshot = null;
    apiData = null;
    apiLoading = false;
    apiError = null;
    uploadedDataset = null;
    _commit();
  }

  Future<void> fetchProphetForecast() async {
    apiLoading = true;
    apiError = null;
    notifyListeners();
    try {
      final res = await http.post(
        Uri.parse('$apiBase/prophet-forecast'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'starting_mrr': startingMRR,
          'growth_rate': growthRate,
          'churn_rate': churnRate,
          'cogs_percent': cogsPercent,
          'marketing_spend': marketingSpend,
          'payroll': payroll,
          'months': forecastMonths,
        }),
      );
      if (res.statusCode < 200 || res.statusCode >= 300) {
        throw Exception('API error ${res.statusCode}');
      }
      apiData = ProphetApiData.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
      apiLoading = false;
    } catch (e) {
      apiLoading = false;
      apiError = e.toString().replaceFirst('Exception: ', '');
    }
    notifyListeners();
  }

  // ── persistence (same partialize list as the React store) ──
  void _save() => Prefs.writeJson(_key, {
        'accountType': accountType?.name,
        'growthRate': growthRate,
        'startingMRR': startingMRR,
        'churnRate': churnRate,
        'cogsPercent': cogsPercent,
        'marketingSpend': marketingSpend,
        'payroll': payroll,
        'forecastMonths': forecastMonths,
        'activeScenario': activeScenario.name,
        'activeTab': activeTab,
        'scenarioCounts': scenarioCounts,
        'totalScenarioRuns': totalScenarioRuns,
        'savedScenarios': savedScenarios.map((s) => s.toJson()).toList(),
        'customSnapshot': customSnapshot?.toJson(),
      });

  void _load() {
    final j = Prefs.readJson(_key);
    if (j.isEmpty) return;
    try {
      accountType = accountTypeFromName(j['accountType'] as String?);
      growthRate = (j['growthRate'] as num?)?.toDouble() ?? growthRate;
      startingMRR = (j['startingMRR'] as num?)?.toDouble() ?? startingMRR;
      churnRate = (j['churnRate'] as num?)?.toDouble() ?? churnRate;
      cogsPercent = (j['cogsPercent'] as num?)?.toDouble() ?? cogsPercent;
      marketingSpend = (j['marketingSpend'] as num?)?.toDouble() ?? marketingSpend;
      payroll = (j['payroll'] as num?)?.toDouble() ?? payroll;
      forecastMonths = (j['forecastMonths'] as num?)?.toInt() ?? forecastMonths;
      activeScenario = ScenarioPreset.values.firstWhere(
          (s) => s.name == j['activeScenario'], orElse: () => ScenarioPreset.base);
      activeTab = (j['activeTab'] as String?) ?? activeTab;
      scenarioCounts = ((j['scenarioCounts'] as Map?) ?? {})
          .map((k, v) => MapEntry(k.toString(), (v as num).toInt()));
      totalScenarioRuns = (j['totalScenarioRuns'] as num?)?.toInt() ?? 0;
      savedScenarios = ((j['savedScenarios'] as List?) ?? const [])
          .map((e) => SavedScenario.fromJson(e as Map<String, dynamic>))
          .toList();
      final cs = j['customSnapshot'];
      customSnapshot = cs is Map<String, dynamic> ? CustomSnapshot.fromJson(cs) : null;
    } catch (_) {
      // Corrupt persisted state — fall back to defaults, like the React store.
    }
  }
}
