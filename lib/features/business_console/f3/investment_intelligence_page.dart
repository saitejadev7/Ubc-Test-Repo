// Feature 3 Flutter page. Implemented against the existing /investments and /pf
// backend endpoints so the React and Flutter clients share portfolio data.
import 'dart:convert';
import 'dart:math' as math;
import 'package:file_picker/file_picker.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../core/api.dart';
import '../core/page_metrics.dart';
import '../core/prefs.dart';
import '../core/theme.dart';

const _f3Tabs = [
  'Overview',
  'Holdings',
  'Analytics',
  'Risk & Protection',
  'Goals',
  'AI Scenarios',
  'Ask Elly'
];
const _assetTypes = ['stock', 'crypto', 'etf', 'fund', 'real_estate'];
double _n(dynamic v) => v is num ? v.toDouble() : double.tryParse('$v') ?? 0;
String _cash(dynamic v) => '\$${_n(v).toStringAsFixed(2)}';

class _F3Holding {
  _F3Holding(Map<String, dynamic> j)
      : id = '${j['id'] ?? ''}',
        symbol = '${j['symbol'] ?? ''}',
        type = '${j['asset_type'] ?? 'stock'}',
        quantity = _n(j['quantity']),
        price = _n(j['buy_price']),
        date = '${j['purchase_date'] ?? ''}';
  final String id, symbol, type, date;
  final double quantity, price;
  double get cost => quantity * price;
}

class InvestmentIntelligencePage extends StatefulWidget {
  const InvestmentIntelligencePage({super.key});
  @override
  State<InvestmentIntelligencePage> createState() =>
      _InvestmentIntelligencePageState();
}

class _InvestmentIntelligencePageState
    extends State<InvestmentIntelligencePage> {
  int tab = 0;
  bool loading = false, sending = false;
  String? error;
  List<_F3Holding> holdings = [];
  Map<String, dynamic> summary = {};
  List<Map<String, dynamic>> snapshots = [],
      markowitz = [],
      insights = [],
      movers = [],
      geographic = [];
  final List<Map<String, String>> chat = [];
  final input = TextEditingController();
  Map<String, dynamic>? report;
  final goals = <Map<String, dynamic>>[];
  Uri url(String p) => Uri.parse('$apiBase$p');
  Future<dynamic> req(String method, String path, {Object? body}) async {
    final u = url(path);
    final headers = {'Content-Type': 'application/json'};
    final r = method == 'POST'
        ? await http.post(u,
            headers: headers, body: body == null ? null : jsonEncode(body))
        : method == 'DELETE'
            ? await http.delete(u)
            : await http.get(u);
    if (r.statusCode < 200 || r.statusCode >= 300) {
      throw Exception('HTTP ${r.statusCode}: ${r.body}');
    }
    return r.body.isEmpty ? null : jsonDecode(r.body);
  }

  @override
  void initState() {
    super.initState();
    final saved = Prefs.readJson('f3-investment-goals')['goals'];
    if (saved is List) {
      goals.addAll(saved.map((item) => Map<String, dynamic>.from(item as Map)));
    }
    load();
  }

  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  Future<void> load() async {
    setState(() => loading = true);
    error = null;
    try {
      final r = await Future.wait([
        req('GET', '/investments/holdings'),
        req('GET', '/investments/summary'),
        req('GET', '/investments/snapshots'),
        req('GET', '/investments/markowitz'),
        req('GET', '/investments/insights'),
        req('GET', '/investments/market-movers'),
        req('GET', '/investments/geographic-exposure')
      ]);
      final h = (r[0] as List)
          .map((e) => _F3Holding(Map<String, dynamic>.from(e)))
          .toList();
      var sn = (r[2] as List).map((e) => Map<String, dynamic>.from(e)).toList();
      if (sn.length < 2 && h.isNotEmpty) {
        try {
          await req('POST', '/investments/snapshots/backfill');
          sn = (await req('GET', '/investments/snapshots') as List)
              .map((e) => Map<String, dynamic>.from(e))
              .toList();
        } catch (_) {}
      }
      final m = Map<String, dynamic>.from(r[5] as Map);
      final geo = (r[6]['by_geography'] as List? ?? [])
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
      final mv = [
        ...(m['gainers'] as List? ?? []),
        ...(m['losers'] as List? ?? [])
      ].map((e) => Map<String, dynamic>.from(e)).toList();
      if (!mounted) return;
      setState(() {
        holdings = h;
        summary = Map<String, dynamic>.from(r[1] as Map);
        snapshots = sn;
        markowitz =
            (r[3] as List).map((e) => Map<String, dynamic>.from(e)).toList();
        insights =
            (r[4] as List).map((e) => Map<String, dynamic>.from(e)).toList();
        movers = mv;
        geographic = geo;
        loading = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          loading = false;
          error =
              'Could not load Feature 3 data. Check backend at $apiBase. $e';
        });
      }
    }
  }

  void toast(String s) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s)));
    }
  }

  Future<void> addHolding() async {
    final f = GlobalKey<FormState>();
    final sym = TextEditingController(),
        qty = TextEditingController(),
        price = TextEditingController();
    String type = 'stock';
    final ok = await showDialog<bool>(
        context: context,
        builder: (c) => StatefulBuilder(
            builder: (c, refresh) => AlertDialog(
                    backgroundColor: EW.bgRaise,
                    title: const Text('Add holding'),
                    content: Form(
                        key: f,
                        child:
                            Column(mainAxisSize: MainAxisSize.min, children: [
                          field(sym, 'Symbol'),
                          const SizedBox(height: 8),
                          DropdownButtonFormField<String>(
                              initialValue: type,
                              decoration: const InputDecoration(
                                  labelText: 'Asset type'),
                              items: _assetTypes
                                  .map((e) => DropdownMenuItem(
                                      value: e,
                                      child: Text(e.replaceAll('_', ' '))))
                                  .toList(),
                              onChanged: (v) =>
                                  refresh(() => type = v ?? 'stock')),
                          const SizedBox(height: 8),
                          field(qty, 'Quantity', number: true),
                          const SizedBox(height: 8),
                          field(price, 'Buy price', number: true)
                        ])),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(c, false),
                          child: const Text('Cancel')),
                      FilledButton(
                          onPressed: () => f.currentState!.validate()
                              ? Navigator.pop(c, true)
                              : null,
                          child: const Text('Add'))
                    ])));
    if (ok != true) return;
    try {
      await req('POST', '/investments/holdings', body: {
        'symbol': sym.text.trim(),
        'asset_type': type,
        'quantity': double.parse(qty.text),
        'buy_price': double.parse(price.text),
        'purchase_date': DateTime.now().toIso8601String().substring(0, 10)
      });
      await load();
    } catch (e) {
      toast('$e');
    }
  }

  Widget field(TextEditingController c, String label, {bool number = false}) =>
      TextFormField(
          controller: c,
          keyboardType: number
              ? const TextInputType.numberWithOptions(decimal: true)
              : null,
          decoration: InputDecoration(labelText: label),
          validator: (v) => v == null || v.trim().isEmpty
              ? 'Required'
              : number && (double.tryParse(v) == null || double.parse(v) <= 0)
                  ? 'Enter a positive number'
                  : null);
  Future<void> importCsv() async {
    final p = await FilePicker.pickFiles(
        type: FileType.custom, allowedExtensions: ['csv'], withData: true);
    if (p.isEmpty) return;
    final file = p.single;
    final bytes = await file.readAsBytes();
    if (bytes.isEmpty) return;
    try {
      final q = http.MultipartRequest(
          'POST', url('/investments/holdings/upload'))
        ..files.add(http.MultipartFile.fromBytes('file', bytes,
            filename: file.name));
      final r = await q.send();
      final body = await r.stream.bytesToString();
      if (r.statusCode < 200 || r.statusCode >= 300) throw Exception(body);
      final data = jsonDecode(body);
      await load();
      toast('Imported ${data['imported']} holding(s)');
    } catch (e) {
      toast('CSV import failed: $e');
    }
  }

  Future<void> deleteHolding(_F3Holding h) async {
    try {
      await req('DELETE', '/investments/holdings/${h.id}');
      await load();
    } catch (e) {
      toast('$e');
    }
  }

  Future<void> clearAll() async {
    final yes = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
                backgroundColor: EW.bgRaise,
                title: const Text('Clear investment data?'),
                content: const Text(
                    'This removes all holdings and portfolio history.'),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(c, false),
                      child: const Text('Cancel')),
                  FilledButton(
                      onPressed: () => Navigator.pop(c, true),
                      child: const Text('Clear'))
                ]));
    if (yes == true) {
      try {
        await req('DELETE', '/investments/holdings');
        await load();
      } catch (e) {
        toast('$e');
      }
    }
  }

  Future<void> ask({bool makeReport = false}) async {
    final question = makeReport
        ? 'Analyze the health of my portfolio. Summarize strengths, weaknesses, and next steps.'
        : input.text.trim();
    if (question.isEmpty) return;
    if (!makeReport) {
      setState(() => chat.add({'role': 'user', 'content': question}));
      input.clear();
    }
    setState(() => sending = true);
    final assets = (summary['assets'] as List? ?? [])
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
    final performance = {
      for (final a in assets) '${a['symbol']}'.toUpperCase(): a
    };
    final cost = holdings.fold<double>(0, (s, h) => s + h.cost);
    try {
      final result = await req('POST', '/pf/portfolio-analysis', body: {
        'data': {
          'question': question,
          'Goals': goals.map((g) => g['name']).join(', '),
          'period': 'Current portfolio',
          'summary': {
            'totalCost': cost,
            'cashBalance': 0,
            'totalCurrentValue': summary['total_value'],
            'totalPnL': summary['profit_loss'],
            'totalReturnPct': summary['return_percentage']
          },
          'holdings': holdings.map((h) {
            final p = performance[h.symbol.toUpperCase()];
            return {
              'symbol': h.symbol,
              'asset_type': h.type,
              'quantity': h.quantity,
              'buy_price': h.price,
              'purchase_date': h.date,
              'costBasis': h.cost,
              'current_price': p?['current_price'],
              'current_value': p?['current_value'],
              'profit_loss': p?['profit_loss'],
              'return_percentage': p?['return_percentage']
            };
          }).toList(),
          'onboarding': {
            'available': false,
            'completedAt': null,
            'age': 35,
            'experienceLevel': 'intermediate',
            'investmentCapital': cost,
            'emergencyCash': 0,
            'communicationStyle': 'simple',
            'investmentStrategies': ['buy_and_hold'],
            'timeHorizon': 'annually',
            'assetInterests': ['stock', 'etf']
          },
          if (!makeReport && chat.isNotEmpty)
            'history': chat.take(chat.length - 1).toList()
        }
      });
      if (makeReport) {
        report = Map<String, dynamic>.from(result);
      } else {
        setState(() => chat.add({
              'role': 'assistant',
              'content':
                  '${result['question_response'] ?? result['summary'] ?? 'Elly could not prepare a response.'}'
            }));
      }
    } catch (e) {
      if (makeReport) {
        toast('Report failed: $e');
      } else {
        setState(() => chat.add({
              'role': 'assistant',
              'content':
                  'Elly could not connect. Check the backend and try again. $e'
            }));
      }
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  Future<void> addGoal() async {
    final name = TextEditingController(), target = TextEditingController();
    final ok = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
                backgroundColor: EW.bgRaise,
                title: const Text('Add investment goal'),
                content: Column(mainAxisSize: MainAxisSize.min, children: [
                  TextField(
                      controller: name,
                      decoration:
                          const InputDecoration(labelText: 'Goal name')),
                  TextField(
                      controller: target,
                      keyboardType: TextInputType.number,
                      decoration:
                          const InputDecoration(labelText: 'Target amount'))
                ]),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(c, false),
                      child: const Text('Cancel')),
                  FilledButton(
                      onPressed: () => Navigator.pop(c, true),
                      child: const Text('Save'))
                ]));
    if (ok == true && name.text.trim().isNotEmpty) {
      setState(() {
        goals.add({'name': name.text.trim(), 'target': _n(target.text)});
        Prefs.writeJson('f3-investment-goals', {'goals': goals});
      });
    }
  }

  @override
  Widget build(BuildContext context) => Container(
      color: EW.bgDeep,
      child: Column(children: [
        Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(24, 18, 24, 15),
            decoration: BoxDecoration(
                color: EW.o(EW.primary, .045),
                border: const Border(bottom: BorderSide(color: EW.hair))),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Icon(Icons.trending_up, color: EW.primary, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text('Investment Intelligence',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style:
                          EW.t(18, weight: FontWeight.w700, color: EW.primary)),
                ),
                const SizedBox(width: 10),
                badge('FEATURE 3')
              ]),
              const SizedBox(height: 5),
              Text(
                  'Portfolio tracking, market data, analytics, and AI-powered scenario planning.',
                  style: EW.t(12, color: EW.fgMuted))
            ])),
        SizedBox(
            height: 48,
            child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  for (var i = 0; i < _f3Tabs.length; i++)
                    InkWell(
                        onTap: () => setState(() => tab = i),
                        child: Container(
                            alignment: Alignment.center,
                            padding: const EdgeInsets.symmetric(horizontal: 13),
                            decoration: BoxDecoration(
                                border: Border(
                                    bottom: BorderSide(
                                        color: tab == i
                                            ? EW.primary
                                            : Colors.transparent,
                                        width: 2))),
                            child: Text(_f3Tabs[i],
                                style: EW.t(12,
                                    weight: tab == i
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color:
                                        tab == i ? EW.primary : EW.fgMuted))))
                ])),
        if (error != null)
          Padding(
              padding: const EdgeInsets.all(8),
              child: Text(error!, style: EW.t(11, color: EW.danger))),
        Expanded(
            child: loading && holdings.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : tab == 6
                    ? chatPage()
                    : RefreshIndicator(
                        onRefresh: load,
                        child: ListView(
                            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                            children: [body()])))
      ]));
  Widget body() => switch (tab) {
        0 => overview(),
        1 => holdingsPage(),
        2 => analytics(),
        3 => risk(),
        4 => goalsPage(),
        5 => aiPage(),
        _ => chatPage()
      };
  Widget overview() {
    final total = summary['total_value'] ?? 0;
    final cost = summary['total_cost'] ?? 0;
    final pnl = summary['profit_loss'] ?? 0;
    final ret = summary['return_percentage'] ?? 0;
    final alloc = <String, double>{};
    for (final a in (summary['assets'] as List? ?? [])) {
      final key = '${a['asset_type']}';
      alloc[key] = (alloc[key] ?? 0) + _n(a['current_value']);
    }
    final cards = <Widget>[
      metric('PORTFOLIO VALUE', _cash(total),
          '${holdings.length} holdings - market value', EW.primary),
      metric('TOTAL COST BASIS', _cash(cost), '', EW.brandHi),
      metric('PROFIT / LOSS', '${_n(pnl) >= 0 ? '+' : ''}${_cash(pnl)}', '',
          _n(pnl) >= 0 ? EW.success : EW.danger),
      metric(
          'RETURN %',
          '${_n(ret) >= 0 ? '+' : ''}${_n(ret).toStringAsFixed(2)}%',
          '',
          EW.primary),
    ];
    final allocation = panel(
        'Portfolio Allocation',
        SizedBox(
            height: EllyPageSizing.chartHeight(context, fraction: .20, min: 145, max: 220),
            child: alloc.isEmpty
                ? empty(
                    'Add holdings to see allocation', Icons.pie_chart_outline)
                : PieChart(PieChartData(
                    sections: alloc.entries
                        .map((e) => PieChartSectionData(
                            value: e.value,
                            title: e.key,
                            radius: 44,
                            color: assetColor(e.key),
                            titleStyle: EW.t(9, weight: FontWeight.w700)))
                        .toList(),
                    centerSpaceRadius: 24))));
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      grid(cards, 210),
      const SizedBox(height: 14),
      grid([
        allocation,
        panel('Portfolio Growth', SizedBox(height: EllyPageSizing.chartHeight(context, fraction: .20, min: 145, max: 220), child: lineChart())),
        geographicPanel(),
      ], 340),
      const SizedBox(height: 14),
      grid([moverPanel('Top Gainers', true), moverPanel('Top Losers', false)],
          300),
      if (insights.isNotEmpty) ...[
        const SizedBox(height: 14),
        panel(
            'Portfolio Insights',
            Column(
                children: insights
                    .take(5)
                    .map((i) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(Icons.lightbulb_outline,
                              color: severity('${i['severity']}')),
                          title: Text('${i['type']}',
                              style: EW.t(13, weight: FontWeight.w700)),
                          subtitle: Text('${i['message']}',
                              style: EW.t(12, color: EW.fgMuted)),
                        ))
                    .toList())),
      ],
    ]);
  }

  Color assetColor(String s) => switch (s.toLowerCase()) {
        'stock' => EW.brandHi,
        'crypto' => EW.warning,
        'etf' => EW.success,
        'fund' => EW.info,
        _ => EW.accent2
      };
  Color severity(String s) => s == 'high'
      ? EW.danger
      : s == 'medium'
          ? EW.warning
          : s == 'low'
              ? EW.success
              : EW.primary;
  Widget geographicPanel() => panel(
        'Geographic Exposure',
        SizedBox(
          height: EllyPageSizing.chartHeight(context, fraction: .20, min: 145, max: 220),
          child: geographic.isEmpty
              ? empty('Geographic exposure unavailable', Icons.public)
              : PieChart(PieChartData(
                  sections: geographic
                      .map((entry) => PieChartSectionData(
                            value: _n(entry['value']),
                            title: '',
                            radius: 44,
                            color: assetColor('${entry['region']}'),
                            titleStyle: EW.t(9, weight: FontWeight.w700),
                          ))
                      .toList(),
                  centerSpaceRadius: 24,
                )),
        ),
      );

  Widget moverPanel(String title, bool up) {
    final list = movers
        .where((m) => (_n(m['percentage_change']) >= 0) == up)
        .take(3)
        .toList();
    final content = list.isEmpty
        ? empty('Market data unavailable', Icons.show_chart)
        : Column(
            children: list
                .map((m) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text('${m['symbol']}',
                          style: EW.t(13, weight: FontWeight.w700)),
                      subtitle: Text(_cash(m['current_price']),
                          style: EW.t(11, color: EW.fgMuted)),
                      trailing: Text(
                          '${_n(m['percentage_change']).toStringAsFixed(2)}%',
                          style: EW.t(13,
                              weight: FontWeight.w700,
                              color: up ? EW.success : EW.danger)),
                    ))
                .toList());
    return panel(title, content);
  }

  Widget holdingsPage() =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Wrap(spacing: 9, runSpacing: 8, children: [
          FilledButton.icon(
              onPressed: addHolding,
              icon: const Icon(Icons.add),
              label: const Text('Add Holding')),
          OutlinedButton.icon(
              onPressed: importCsv,
              icon: const Icon(Icons.upload_file),
              label: const Text('Import CSV')),
          if (holdings.isNotEmpty)
            TextButton.icon(
                onPressed: clearAll,
                icon: const Icon(Icons.delete_outline, color: EW.danger),
                label:
                    const Text('Clear all', style: TextStyle(color: EW.danger)))
        ]),
        const SizedBox(height: 14),
        panel(
            'Portfolio Holdings',
            holdings.isEmpty
                ? empty('No holdings yet - add manually or import a CSV',
                    Icons.account_balance_wallet_outlined)
                : SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                        columns: const [
                          DataColumn(label: Text('SYMBOL')),
                          DataColumn(label: Text('ASSET TYPE')),
                          DataColumn(label: Text('QUANTITY')),
                          DataColumn(label: Text('BUY PRICE')),
                          DataColumn(label: Text('CURRENT PRICE')),
                          DataColumn(label: Text('P / L')),
                          DataColumn(label: Text('RETURN %')),
                          DataColumn(label: Text(''))
                        ],
                        rows: holdings.map((h) {
                          final a = asset(h.symbol);
                          final p = _n(a?['current_price']),
                              pl = _n(a?['profit_loss']);
                          return DataRow(cells: [
                            DataCell(Text(h.symbol)),
                            DataCell(Text(h.type.replaceAll('_', ' '))),
                            DataCell(Text('${h.quantity}')),
                            DataCell(Text(_cash(h.price))),
                            DataCell(Text(p == 0 ? '-' : _cash(p))),
                            DataCell(Text(p == 0 ? '-' : _cash(pl),
                                style: TextStyle(
                                    color: pl >= 0 ? EW.success : EW.danger))),
                            DataCell(Text(p == 0
                                ? '-'
                                : '${_n(a?['return_percentage']).toStringAsFixed(2)}%')),
                            DataCell(IconButton(
                                onPressed: () => deleteHolding(h),
                                icon: const Icon(Icons.delete_outline,
                                    color: EW.danger)))
                          ]);
                        }).toList())))
      ]);
  Map<String, dynamic>? asset(String s) {
    for (final e in (summary['assets'] as List? ?? [])) {
      if ('${e['symbol']}'.toUpperCase() == s.toUpperCase()) {
        return Map<String, dynamic>.from(e);
      }
    }
    return null;
  }

  ({double min, double max, double step}) _axisBounds(List<double> values) {
    final lo = values.reduce(math.min);
    final hi = values.reduce(math.max);
    final rawSpan = (hi - lo).abs();
    final step = rawSpan <= 12
        ? 5.0
        : rawSpan <= 45
            ? 10.0
            : 20.0;
    final pad = math.max(step * 0.65, rawSpan * 0.14);
    var minBound = ((lo - pad) / step).floor() * step;
    var maxBound = ((hi + pad) / step).ceil() * step;
    if (maxBound - minBound < step * 2) {
      minBound -= step;
      maxBound += step;
    }
    return (min: minBound, max: maxBound, step: step);
  }

  Widget analytics() {
    final validPoints = markowitz
        .where((e) => e['risk'] != null && e['ret'] != null)
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();

    final chartHeight = EllyPageSizing.chartHeight(
      context,
      fraction: .28,
      min: 200,
      max: 270,
    );

    if (validPoints.isEmpty) {
      return panel(
        'Markowitz Risk-Return Plot',
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(
            'Annualised volatility (%) vs CAGR (%) - bubble size = position value',
            style: EW.t(12, color: EW.fgMuted),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: chartHeight,
            child: empty('Add holdings to see risk-return analysis', Icons.bar_chart),
          ),
        ]),
      );
    }

    final xBounds = _axisBounds(validPoints.map((e) => _n(e['risk'])).toList());
    final yBounds = _axisBounds(validPoints.map((e) => _n(e['ret'])).toList());
    final sqrtValues = validPoints
        .map((e) => math.sqrt(math.max(0.0, _n(e['value']))))
        .toList();
    final minSqrt = sqrtValues.reduce(math.min);
    final maxSqrt = sqrtValues.reduce(math.max);

    double radiusFor(dynamic rawValue) {
      final sv = math.sqrt(math.max(0.0, _n(rawValue)));
      if ((maxSqrt - minSqrt).abs() < 1e-6) return 8.5;
      final t = ((sv - minSqrt) / (maxSqrt - minSqrt)).clamp(0.0, 1.0);
      return 6.0 + t * 8.0;
    }

    final spots = <ScatterSpot>[
      for (final e in validPoints)
        ScatterSpot(
          _n(e['risk']),
          _n(e['ret']),
          dotPainter: FlDotCirclePainter(
            color: assetColor('${e['asset_type']}'),
            radius: radiusFor(e['value']),
            strokeWidth: 1.4,
            strokeColor: EW.primary,
          ),
        ),
    ];

    return panel(
      'Markowitz Risk-Return Plot',
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(
          'Annualised volatility (%) vs CAGR (%) - bubble size = position value',
          style: EW.t(12, color: EW.fgMuted),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: chartHeight,
          child: ScatterChart(
            ScatterChartData(
              minX: xBounds.min,
              maxX: xBounds.max,
              minY: yBounds.min,
              maxY: yBounds.max,
              scatterSpots: spots,
              clipData: const FlClipData.none(),
              borderData: FlBorderData(
                show: true,
                border: const Border(
                  left: BorderSide(color: EW.hair, width: 1),
                  bottom: BorderSide(color: EW.hair, width: 1),
                ),
              ),
              gridData: FlGridData(
                show: true,
                drawVerticalLine: true,
                horizontalInterval: yBounds.step,
                verticalInterval: xBounds.step,
                getDrawingHorizontalLine: (_) =>
                    const FlLine(color: EW.grid, strokeWidth: 1, dashArray: [3, 3]),
                getDrawingVerticalLine: (_) =>
                    const FlLine(color: EW.grid, strokeWidth: 1, dashArray: [3, 3]),
              ),
              scatterTouchData: ScatterTouchData(
                enabled: true,
                touchTooltipData: ScatterTouchTooltipData(
                  getTooltipColor: (_) => EW.cTooltipBg,
                  getTooltipItems: (touchedSpot) {
                    var bestIdx = 0;
                    var bestDist = double.infinity;
                    for (var i = 0; i < validPoints.length; i++) {
                      final dx = _n(validPoints[i]['risk']) - touchedSpot.x;
                      final dy = _n(validPoints[i]['ret']) - touchedSpot.y;
                      final d = dx * dx + dy * dy;
                      if (d < bestDist) {
                        bestDist = d;
                        bestIdx = i;
                      }
                    }
                    final item = validPoints[bestIdx];
                    final sym = '${item['symbol'] ?? ''}';
                    final riskPct = _n(item['risk']).toStringAsFixed(1);
                    final retPct = _n(item['ret']).toStringAsFixed(1);
                    final val = _cash(item['value']);
                    return ScatterTooltipItem(
                      '$sym\nRisk: $riskPct% • CAGR: $retPct%\n$val',
                      textStyle: EW.t(11, weight: FontWeight.w600, color: EW.fg),
                    );
                  },
                ),
              ),
              titlesData: FlTitlesData(
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 40,
                    interval: yBounds.step,
                    minIncluded: false,
                    maxIncluded: false,
                    getTitlesWidget: (v, m) => SideTitleWidget(
                      meta: m,
                      space: 6,
                      child: Text('${v.toInt()}%',
                          style: EW.t(9.5, color: EW.fgMuted)),
                    ),
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 28,
                    interval: xBounds.step,
                    minIncluded: false,
                    maxIncluded: false,
                    getTitlesWidget: (v, m) => SideTitleWidget(
                      meta: m,
                      space: 6,
                      child: Text('${v.toInt()}%',
                          style: EW.t(9.5, color: EW.fgMuted)),
                    ),
                  ),
                ),
                topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false)),
                rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false)),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 6,
          children: [
            for (final e in validPoints)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: assetColor('${e['asset_type']}'),
                      shape: BoxShape.circle,
                      border: Border.all(color: EW.primary, width: 0.8),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${e['symbol']} (${_n(e['risk']).toStringAsFixed(0)}%/${_n(e['ret']).toStringAsFixed(0)}%)',
                    style: EW.t(10, color: EW.fgMuted),
                  ),
                ],
              ),
          ],
        ),
      ]),
    );
  }
  Widget risk() {
    final d = Map<String, dynamic>.from(summary['diversification'] ?? {});
    final types = (d['distinct_asset_types'] as List? ?? []).length;
    final list = summary['assets'] as List? ?? [];
    Map<String, dynamic>? largest;
    if (list.isNotEmpty) {
      largest = list.map((e) => Map<String, dynamic>.from(e)).reduce(
          (a, b) => _n(a['current_value']) > _n(b['current_value']) ? a : b);
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      panel(
          'Risk Profile: Balanced',
          const Text(
              'Your strategy balances capital preservation and steady returns.')),
      const SizedBox(height: 14),
      grid([
        metric('MAX DRAWDOWN', '-', 'Peak-to-trough - all time', EW.success),
        metric('LARGEST POSITION',
            largest == null ? '-' : '${largest['symbol']}', '', EW.primary),
        metric(
            'DIVERSIFICATION',
            '${d['score'] ?? 0}/100',
            types == 0 ? 'Needs diversification' : '$types asset types',
            EW.danger),
        metric(
            'HOLDINGS', '${holdings.length}', '$types asset types', EW.primary)
      ], 190),
      const SizedBox(height: 14),
      panel(
          'Active Strategies',
          badge(
              holdings.isEmpty ? 'Add holdings to review risk' : 'Buy & Hold')),
      const SizedBox(height: 14),
      panel(
          'Buy & Hold - Key Risks',
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            for (final x in [
              'Large market drawdowns can test conviction - avoid reacting to short-term volatility.',
              'Rebalancing can prevent unintended concentration in winning positions.',
              'Review your strategy as goals and life circumstances change.'
            ])
              ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.warning_amber, color: EW.warning),
                  title: Text(x, style: EW.t(12, color: EW.fg2))),
            const Divider(),
            Text('PROTECTION STRATEGIES',
                style: EW.t(11, weight: FontWeight.w700, color: EW.fgMuted)),
            ListTile(
                leading:
                    const Icon(Icons.check_circle_outline, color: EW.success),
                title: Text('Annual Portfolio Review',
                    style: EW.t(13, weight: FontWeight.w700)),
                subtitle: Text('Review your allocation once per year.',
                    style: EW.t(12, color: EW.fgMuted)))
          ]))
    ]);
  }

  Widget goalsPage() =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
              child: Text('Investment Goals',
                  style: EW.t(18, weight: FontWeight.w700))),
          FilledButton.icon(
              onPressed: addGoal,
              icon: const Icon(Icons.add),
              label: const Text('Add Goal'))
        ]),
        const SizedBox(height: 14),
        if (goals.isEmpty)
          panel(
              'Set a portfolio goal to get started',
              empty(
                  'Track buy-and-hold targets, dollar-cost-average pace, or growth milestones.',
                  Icons.track_changes))
        else
          ...goals.map((g) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: panel(
                  '${g['name']}',
                  Text(
                      'Target ${_cash(g['target'])} - Current portfolio ${_cash(summary['total_value'])}',
                      style: EW.t(12, color: EW.fgMuted)))))
      ]);
  Widget aiPage() =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(
            'Auto-generated portfolio health report - strengths, weaknesses, and next steps based on your holdings and profile. For a full conversation, switch to Ask Elly.',
            style: EW.t(12, color: EW.fgMuted)),
        const SizedBox(height: 14),
        panel(
            'PORTFOLIO HEALTH REPORT',
            Row(children: [
              badge('Cashflow linked'),
              const Spacer(),
              OutlinedButton.icon(
                  onPressed: sending ? null : () => ask(makeReport: true),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Refresh'))
            ])),
        const SizedBox(height: 14),
        if (report == null)
          panel(
              'Report',
              empty(
                  holdings.isEmpty
                      ? 'Add holdings first - the report generates once your portfolio has data.'
                      : 'Select Refresh to generate your portfolio health report.',
                  Icons.auto_awesome))
        else
          for (final k in ['summary', 'pros', 'cons', 'next_steps'])
            panel(
                k.replaceAll('_', ' ').toUpperCase(),
                report![k] is List
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: (report![k] as List)
                            .map((e) => Padding(
                                padding: const EdgeInsets.only(bottom: 7),
                                child: Text('- $e',
                                    style: EW.t(12, color: EW.fg2))))
                            .toList())
                    : Text('${report![k] ?? ''}',
                        style: EW.t(12, color: EW.fg2)))
      ]);
  Widget chatPage() => Column(children: [
        Expanded(
          child: chat.isEmpty
              ? Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Container(
                      width: 64,
                      height: 64,
                      decoration: const BoxDecoration(
                          shape: BoxShape.circle, color: EW.brandHi),
                      child: const Icon(Icons.auto_awesome,
                          color: Colors.white, size: 30)),
                  const SizedBox(height: 16),
                  Text('Ask Elly anything about your investments',
                      style: EW.t(18, weight: FontWeight.w700, color: EW.fg2),
                      textAlign: TextAlign.center),
                  const SizedBox(height: 8),
                  Text(
                      holdings.isEmpty
                          ? 'Add holdings to your portfolio first so Elly can give you personalised analysis.'
                          : 'Ask about your portfolio, risk, goals, or investment strategy.',
                      style: EW.t(13, color: EW.fgMuted),
                      textAlign: TextAlign.center)
                ]))
              : ListView.builder(
                  itemCount: chat.length,
                  itemBuilder: (context, index) {
                    final message = chat[index];
                    final isUser = message['role'] == 'user';
                    return Align(
                      alignment:
                          isUser ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        constraints: const BoxConstraints(maxWidth: 760),
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: isUser ? EW.surface3 : EW.bgRaise,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: EW.hair),
                        ),
                        child: Text(message['content'] ?? '',
                            style: EW.t(13, color: EW.fg2)),
                      ),
                    );
                  },
                ),
        ),
        const Divider(),
        Row(children: [
          Expanded(
              child: TextField(
                  controller: input,
                  minLines: 1,
                  maxLines: 4,
                  onSubmitted: (_) => ask(),
                  decoration: InputDecoration(
                      hintText: holdings.isEmpty
                          ? 'Add holdings to start chatting'
                          : 'Ask Elly about your investments',
                      filled: true,
                      fillColor: EW.bgRaise))),
          const SizedBox(width: 8),
          FilledButton.icon(
              onPressed: sending ? null : ask,
              style: FilledButton.styleFrom(
                backgroundColor: EW.brand,
                foregroundColor: Colors.white,
                disabledBackgroundColor: EW.brandDeep,
                disabledForegroundColor: Colors.white,
              ),
              icon: sending
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ))
                  : const Icon(Icons.send, size: 16),
              label: Text(
                sending ? 'Sending…' : 'Ask',
                style: EW.t(12, weight: FontWeight.w700, color: Colors.white),
              ))
        ]),
        Align(
            alignment: Alignment.centerLeft,
            child: Text('Responses include portfolio and goals context',
                style: EW.t(10, color: EW.fgFaint)))
      ]);
  Widget lineChart() {
    if (snapshots.isEmpty) {
      return empty('Add holdings to see portfolio growth', Icons.show_chart);
    }
    final points = snapshots
        .asMap()
        .entries
        .map((e) => FlSpot(e.key.toDouble(), _n(e.value['total_value'])))
        .toList();
    return LineChart(LineChartData(
        gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (_) => const FlLine(color: EW.grid)),
        titlesData: FlTitlesData(
            leftTitles: AxisTitles(
                sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 48,
                    minIncluded: false,
                    maxIncluded: false,
                    getTitlesWidget: (v, m) => Text(
                        '\$${(v / 1000).toStringAsFixed(0)}k',
                        style: EW.t(9, color: EW.fgMuted)))),
            bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 28,
                    minIncluded: false,
                    maxIncluded: false,
                    getTitlesWidget: (v, m) {
                      final i = v.toInt();
                      return i >= 0 &&
                              i < snapshots.length &&
                              i % ((snapshots.length / 4).ceil()) == 0
                          ? SideTitleWidget(
                              meta: m,
                              space: 6,
                              child: Text('${snapshots[i]['date']}'.substring(5),
                                  style: EW.t(9, color: EW.fgMuted)),
                            )
                          : const SizedBox.shrink();
                    })),
            topTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false))),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
              spots: points,
              color: EW.success,
              barWidth: 2,
              dotData: FlDotData(show: points.length < 15),
              belowBarData:
                  BarAreaData(show: true, color: EW.o(EW.success, .08)))
        ]));
  }

  Widget grid(List<Widget> children, double minWidth) =>
      LayoutBuilder(builder: (context, constraints) {
        final columns = (constraints.maxWidth / minWidth).floor().clamp(1, 4);
        final itemWidth = (constraints.maxWidth - 12 * (columns - 1)) / columns;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: children
              .map((child) => SizedBox(width: itemWidth, child: child))
              .toList(),
        );
      });
  Widget metric(String title, String value, String sub, Color color) => panel(
      title,
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title,
            style: EW.t(10,
                weight: FontWeight.w700,
                color: EW.fgMuted,
                letterSpacing: .45)),
        const SizedBox(height: 10),
        Text(value,
            style: EW.t(23, weight: FontWeight.w700, color: color),
            maxLines: 1,
            overflow: TextOverflow.ellipsis),
        if (sub.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(sub,
              style: EW.t(10, color: EW.fgMuted),
              maxLines: 1,
              overflow: TextOverflow.ellipsis)
        ]
      ]));
  Widget panel(String title, Widget child) => Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
          color: EW.o(EW.primary, .055),
          border: Border.all(color: EW.hair),
          borderRadius: BorderRadius.circular(14)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title,
            style: EW.t(14, weight: FontWeight.w700, color: EW.primary)),
        const SizedBox(height: 11),
        child
      ]));
  Widget empty(String text, IconData icon) => SizedBox(
      height: 145,
      child: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, color: EW.fgFaint, size: 28),
        const SizedBox(height: 8),
        Text(text,
            style: EW.t(12, color: EW.fgMuted), textAlign: TextAlign.center)
      ])));
  Widget badge(String text) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
          color: EW.surface2, borderRadius: BorderRadius.circular(6)),
      child: Text(text,
          style: EW.t(9,
              weight: FontWeight.w700, color: EW.primary, letterSpacing: .3)));
}
