import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:file_picker/file_picker.dart';
import '../core/api.dart';
import '../core/page_metrics.dart';

class PersonalFinancePage extends StatefulWidget {
  const PersonalFinancePage({super.key});
  @override
  State<PersonalFinancePage> createState() => _PersonalFinancePageState();
}

class _PersonalFinancePageState extends State<PersonalFinancePage> {
  final tabs = const [
    'Overview',
    'Transactions',
    'Budgets',
    'Cash Flow',
    'Insights',
    'Goals'
  ];
  int tab = 0;
  bool loading = true;
  String? error;
  String period = 'All';
  String txFilter = 'All';
  String search = '';
  List<Map<String, dynamic>> tx = [], budgets = [], goals = [];
  List<String> insights = [];
  Map<String, dynamic> summary = {};
  final searchController = TextEditingController();
  final chatController = TextEditingController();
  final List<Map<String, String>> chatMessages = [];
  bool sendingChat = false;

  @override
  void initState() {
    super.initState();
    load();
  }

  @override
  void dispose() {
    searchController.dispose();
    chatController.dispose();
    super.dispose();
  }

  Future<void> load() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final rs = await Future.wait([
        http.get(Uri.parse('$apiBase/pf/transactions')),
        http.get(Uri.parse('$apiBase/pf/summary')),
        http.get(Uri.parse('$apiBase/pf/insights')),
        http.get(Uri.parse('$apiBase/pf/budgets')),
        http.get(Uri.parse('$apiBase/pf/goals')),
      ]).timeout(const Duration(seconds: 18));
      for (final r in rs) {
        if (r.statusCode < 200 || r.statusCode >= 300) {
          throw Exception('HTTP ${r.statusCode}: ${r.body}');
        }
      }
      final ntx = (jsonDecode(rs[0].body) as List)
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
      final ns = Map<String, dynamic>.from(jsonDecode(rs[1].body));
      final rawInsights = jsonDecode(rs[2].body);
      final ni = rawInsights is List
          ? rawInsights
              .map((e) => e is Map
                  ? (e['message'] ?? e['text'] ?? e.toString()).toString()
                  : '$e')
              .toList()
          : <String>[];
      final nb = (jsonDecode(rs[3].body) as List)
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
      final ng = (jsonDecode(rs[4].body) as List)
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
      if (mounted) {
        setState(() {
          tx = ntx;
          summary = ns;
          insights = ni;
          budgets = nb;
          goals = ng;
          loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          error = '$e';
          loading = false;
        });
      }
    }
  }

  double numVal(dynamic v) =>
      v is num ? v.toDouble() : double.tryParse('$v') ?? 0;
  String money(dynamic v) {
    final n = numVal(v);
    final abs = n.abs();
    final text = abs >= 1000000
        ? '\$${(abs / 1000000).toStringAsFixed(1)}m'
        : abs >= 1000
            ? '\$${(abs / 1000).toStringAsFixed(1)}k'
            : '\$${abs.toStringAsFixed(0)}';
    return n < 0 ? '-$text' : text;
  }

  String amount(dynamic v) => '\$${numVal(v).toStringAsFixed(2)}';
  Color get purple => const Color(0xFFCBB5FF);
  Color get muted => const Color(0xFFA99DBF);
  Color get green => const Color(0xFF65E99C);
  Color get red => const Color(0xFFFF7777);
  Color get canvas => const Color(0xFF211633);
  Color get surface => const Color(0xFF2A1E3E);

  Color categoryColor(String category) {
    switch (category.toLowerCase().trim()) {
      case 'housing':
        return const Color(0xFFF17BB8);
      case 'groceries':
        return const Color(0xFF65E99C);
      case 'dining':
        return const Color(0xFFFFD34E);
      case 'transport':
        return const Color(0xFF7DB8FF);
      case 'utilities':
        return const Color(0xFFC6A0F6);
      case 'health':
        return const Color(0xFF4DD0E1);
      case 'entertainment':
        return const Color(0xFFFF984F);
      case 'subscriptions':
        return const Color(0xFFD78BEA);
      case 'shopping':
        return const Color(0xFFFF7777);
      case 'savings':
        return const Color(0xFF9B95FF);
      default:
        const palette = [
          Color(0xFFF17BB8),
          Color(0xFF65E99C),
          Color(0xFFFFD34E),
          Color(0xFF7DB8FF),
          Color(0xFFC6A0F6),
          Color(0xFF4DD0E1),
          Color(0xFFFF984F)
        ];
        return palette[category.hashCode.abs() % palette.length];
    }
  }

  @override
  Widget build(BuildContext context) => Container(
        color: canvas,
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SizedBox(
              height: 42,
              child: LayoutBuilder(builder: (context, constraints) {
                final showChatPanel = constraints.maxWidth >= 1120;
                return Row(children: [
                  Expanded(
                    child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(children: [
                          for (var i = 0; i < tabs.length; i++)
                            InkWell(
                                onTap: () => setState(() => tab = i),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 17, vertical: 12),
                                  decoration: BoxDecoration(
                                      color: tab == i
                                          ? const Color(0xFF39284F)
                                          : Colors.transparent,
                                      border: Border(
                                          bottom: BorderSide(
                                              color: tab == i
                                                  ? purple
                                                  : Colors.transparent,
                                              width: 2))),
                                  child: Text(tabs[i],
                                      style: TextStyle(
                                          color: tab == i ? purple : muted,
                                          fontSize: 12,
                                          fontWeight: tab == i
                                              ? FontWeight.w700
                                              : FontWeight.w500)),
                                )),
                        ])),
                  ),
                  if (!showChatPanel)
                    IconButton(
                      tooltip: 'Ask ELLY',
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      constraints:
                          const BoxConstraints.tightFor(width: 40, height: 40),
                      onPressed: _openAskElly,
                      icon: Icon(Icons.chat_bubble_outline,
                          size: 17, color: purple),
                    ),
                ]);
              })),
          Expanded(
              child: loading
                  ? const Center(child: CircularProgressIndicator())
                  : error != null
                      ? _errorView()
                      : LayoutBuilder(builder: (context, constraints) {
                          final wide = constraints.maxWidth >= 850;
                          final showChat = constraints.maxWidth >= 1120;
                          return Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (wide)
                                  SizedBox(width: 218, child: _filters()),
                                Expanded(child: _tabContent()),
                                if (showChat)
                                  SizedBox(width: 250, child: _askEllyPanel()),
                              ]);
                        })),
        ]),
      );

  Widget _filters() => Container(
      decoration: BoxDecoration(
          border: Border(
              right: BorderSide(color: Colors.white.withValues(alpha: .08)))),
      padding: const EdgeInsets.fromLTRB(14, 18, 14, 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('DATA SOURCES', style: _eyebrow()),
          _pill('${tx.length} txn')
        ]),
        const SizedBox(height: 14),
        _actionButton('â†‘  Import Bank Statement', _importCsv),
        const SizedBox(height: 8),
        _outlineButton('+ Add Transaction', _addTransaction),
        const SizedBox(height: 28),
        Text('PERIOD', style: _eyebrow()),
        const SizedBox(height: 10),
        for (final p in [
          'All',
          'Last 30 days',
          'Last 3 months',
          'Last 6 months',
          'This year'
        ])
          InkWell(
              onTap: () => setState(() => period = p),
              child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                  decoration: BoxDecoration(
                      color: period == p
                          ? const Color(0xFF392A4E)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(7)),
                  child: Text('${period == p ? 'â€º ' : ''}$p',
                      style: TextStyle(
                          color: period == p ? purple : muted,
                          fontSize: 12,
                          fontWeight: period == p
                              ? FontWeight.w700
                              : FontWeight.w500)))),
        const Spacer(),
        TextButton.icon(
            onPressed: () => setState(() {
                  tab = 0;
                  period = 'All';
                  txFilter = 'All';
                  search = '';
                  searchController.clear();
                }),
            icon: const Icon(Icons.restart_alt, size: 15),
            label: const Text('Start over'),
            style: TextButton.styleFrom(
                foregroundColor: muted, alignment: Alignment.centerLeft)),
      ]));

  Widget _tabContent() {
    switch (tab) {
      case 0:
        return _overview();
      case 1:
        return _transactions();
      case 2:
        return _budgets();
      case 3:
        return _cashFlow();
      case 4:
        return _insights();
      default:
        return _goals();
    }
  }

  Widget _overview() => ListView(padding: const EdgeInsets.all(18), children: [
        if (budgets.isEmpty)
          _notice(
              Icons.savings_outlined,
              'No budgets set yet',
              'Set monthly limits per category to track spending and unlock overspending alerts.',
              'Set Budgets →',
              () => setState(() => tab = 2)),
        const SizedBox(height: 16),
        LayoutBuilder(builder: (c, b) {
          final cols = b.maxWidth > 820
              ? 4
              : b.maxWidth > 480
                  ? 2
                  : 1;
          final vals = [
            ['TOTAL INCOME', money(summary['income']), green],
            ['TOTAL EXPENSES', money(summary['expenses']), red],
            [
              'NET CASH FLOW',
              money(summary['net_cash_flow']),
              numVal(summary['net_cash_flow']) >= 0 ? green : red
            ],
            [
              'SAVINGS RATE',
              '${numVal(summary['savings_rate']).toStringAsFixed(0)}%',
              const Color(0xFFFFB52E)
            ],
          ];
          return GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: cols,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              // A one-column mobile tile still needs enough height for the
              // accent, padding, label and value without compressing them.
              childAspectRatio: cols == 1 ? 2.0 : 1.45,
              children: [
                for (final v in vals)
                  _metric(v[0] as String, v[1] as String, v[2] as Color)
              ]);
        }),
        const SizedBox(height: 16),
        LayoutBuilder(builder: (c, b) {
          final split = b.maxWidth > 650;
          if (split) {
            return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: _categoryPanel()),
              const SizedBox(width: 12),
              Expanded(child: _healthPanel())
            ]);
          }
          return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _categoryPanel(),
                const SizedBox(height: 2),
                _healthPanel()
              ]);
        }),
        const SizedBox(height: 16),
        _panel(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('INCOME SOURCES', style: _eyebrow()),
          const SizedBox(height: 18),
          Text(
              numVal(summary['income']) <= 0
                  ? 'No income recorded.'
                  : 'Total recorded income: ${money(summary['income'])}',
              style: TextStyle(
                  color: muted, fontSize: 12, fontStyle: FontStyle.italic))
        ])),
        const SizedBox(height: 8),
        _sectionTitle('RECENT TRANSACTIONS'),
        if (tx.isEmpty)
          _empty('No transactions recorded yet.')
        else
          ...tx.reversed.take(4).map(_transactionRow),
      ]);

  Widget _transactions() =>
      ListView(padding: const EdgeInsets.all(18), children: [
        Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                  width: 210,
                  child: TextField(
                      controller: searchController,
                      onChanged: (v) => setState(() => search = v),
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                      decoration: _inputDecoration(
                          'Search description...', Icons.search))),
              _dropFilter(),
              _filterChips(),
              Text('${_filteredTx().length} of ${tx.length}',
                  style: TextStyle(color: muted, fontSize: 11)),
              _actionButton('+ Add Transaction', _addTransaction)
            ]),
        const SizedBox(height: 16),
        if (_filteredTx().isEmpty)
          _empty('No transactions match this filter.')
        else
          _transactionTable(),
      ]);

  List<Map<String, dynamic>> _filteredTx() => tx.where((t) {
        final text =
            '${t['description'] ?? ''} ${t['category'] ?? ''}'.toLowerCase();
        final type = (t['type'] ?? '').toString().toLowerCase();
        return text.contains(search.toLowerCase()) &&
            (txFilter == 'All' || type == txFilter.toLowerCase());
      }).toList();
  Widget _dropFilter() => Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.white12)),
      child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
              value: period,
              dropdownColor: surface,
              style: const TextStyle(color: Colors.white, fontSize: 12),
              items: [
                'All',
                'Last 30 days',
                'Last 3 months',
                'Last 6 months',
                'This year'
              ].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (v) => setState(() => period = v ?? 'All'))));
  Widget _filterChips() => Wrap(
        spacing: 4,
        children: [
          for (final filter in ['All', 'Income', 'Expense'])
            _transactionTypeButton(
              label: filter,
              selected: txFilter == filter,
              onTap: () => setState(() => txFilter = filter),
            ),
        ],
      );

  Widget _transactionTypeButton({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) => Semantics(
        button: true,
        selected: selected,
        label: '$label transaction filter',
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: onTap,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: selected ? purple : surface,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: selected ? purple : Colors.white12,
                ),
              ),
              child: Text(
                label,
                style: TextStyle(
                  color: selected
                      ? const Color(0xFF241839)
                      : const Color(0xFFC8B8D9),
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
          ),
        ),
      );
  Widget _transactionTable() => _panel(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: 760,
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          vertical: 11, horizontal: 8),
                      color: const Color(0xFF39284F),
                      child: Row(children: [
                        for (final h in [
                          'DATE',
                          'DESCRIPTION',
                          'CATEGORY',
                          'AMOUNT',
                          'SOURCE'
                        ])
                          Expanded(
                            flex: h == 'DESCRIPTION' ? 3 : 2,
                            child: Text(h,
                                style: _eyebrow(),
                                overflow: TextOverflow.ellipsis),
                          ),
                      ]),
                    ),
                    for (final t in _filteredTx())
                      Container(
                        padding: const EdgeInsets.symmetric(
                            vertical: 13, horizontal: 8),
                        decoration: BoxDecoration(
                          border: Border(
                              bottom: BorderSide(
                                  color: Colors.white.withValues(alpha: .06))),
                          color: Colors.white.withValues(alpha: .015),
                        ),
                        child: Row(children: [
                          Expanded(
                              flex: 2,
                              child: Text('${t['date'] ?? 'â€”'}',
                                  style: TextStyle(color: muted, fontSize: 11),
                                  overflow: TextOverflow.ellipsis)),
                          Expanded(
                              flex: 3,
                              child: Text(
                                  '${t['description'] ?? 'Transaction'}',
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600),
                                  overflow: TextOverflow.ellipsis)),
                          Expanded(
                              flex: 2,
                              child: Text('${t['category'] ?? 'Other'}',
                                  style: TextStyle(color: purple, fontSize: 11),
                                  overflow: TextOverflow.ellipsis)),
                          Expanded(
                              flex: 2,
                              child: Text(amount(t['amount']),
                                  style: TextStyle(
                                      color: (t['type'] ?? '')
                                                  .toString()
                                                  .toLowerCase() ==
                                              'income'
                                          ? green
                                          : red,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700),
                                  overflow: TextOverflow.ellipsis)),
                          Expanded(
                              flex: 2,
                              child: Row(children: [
                                Expanded(
                                    child: Text('${t['source'] ?? 'MANUAL'}',
                                        style: TextStyle(
                                            color: muted, fontSize: 10),
                                        overflow: TextOverflow.ellipsis)),
                                IconButton(
                                    tooltip: 'Delete transaction',
                                    visualDensity: VisualDensity.compact,
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(
                                        minWidth: 26, minHeight: 26),
                                    onPressed: () =>
                                        _deleteTransaction('${t['id']}'),
                                    icon: Icon(Icons.close,
                                        size: 14, color: red)),
                              ])),
                        ]),
                      ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Wrap(
                  spacing: 16,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text('Income: ${amount(_sum(tx, 'income'))}',
                        style: TextStyle(color: green, fontSize: 11)),
                    Text('Expenses: ${amount(_sum(tx, 'expense'))}',
                        style: TextStyle(color: red, fontSize: 11)),
                    Text('${_filteredTx().length} transactions',
                        style: TextStyle(color: muted, fontSize: 11)),
                  ]),
            ),
          ],
        ),
      );
  double _sum(List<Map<String, dynamic>> list, String type) => list
      .where((t) => (t['type'] ?? '').toString().toLowerCase() == type)
      .fold(0.0, (s, t) => s + numVal(t['amount']));

  Widget _budgets() => ListView(padding: const EdgeInsets.all(18), children: [
        _notice(
            Icons.savings_outlined,
            'Set your monthly spending limits',
            'Click “Set limit” on a category below to start tracking budget progress. ELLY will alert you when you are approaching or over your limit.',
            null,
            null),
        const SizedBox(height: 20),
        _sectionTitle('CATEGORIES WITH ACTIVITY'),
        if (budgets.isEmpty && tx.isEmpty)
          _empty(
              'No category activity yet. Import a bank statement or add a transaction to see categories here.'),
        if (budgets.isNotEmpty || tx.isNotEmpty)
          LayoutBuilder(builder: (c, b) {
            final cols = b.maxWidth > 800
                ? 3
                : b.maxWidth > 480
                    ? 2
                    : 1;
            final categories = <String>{
              ...budgets.map((e) => '${e['category'] ?? 'Other'}'),
              ...tx.map((e) => '${e['category'] ?? 'Other'}')
            }.toList();
            return GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: cols,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: cols == 1 ? 1.55 : 1.05,
                children: [for (final cat in categories) _budgetCard(cat)]);
          }),
        const SizedBox(height: 14),
        _sectionTitle('OTHER CATEGORIES'),
        LayoutBuilder(builder: (c, b) {
          final cols = b.maxWidth > 800
              ? 3
              : b.maxWidth > 480
                  ? 2
                  : 1;
          const cats = [
            'Groceries',
            'Dining',
            'Transport',
            'Utilities',
            'Health',
            'Entertainment',
            'Subscriptions',
            'Shopping',
            'Savings'
          ];
          return GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: cols,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: cols == 1 ? 1.55 : 1.05,
              children: [
                for (final cat in cats
                    .where((x) => !budgets.any((e) => e['category'] == x)))
                  _budgetCard(cat)
              ]);
        }),
      ]);
  Widget _budgetCard(String cat) {
    final found =
        budgets.where((b) => '${b['category'] ?? ''}' == cat).toList();
    final spent = tx
        .where((t) =>
            '${t['category'] ?? ''}' == cat &&
            '${t['type'] ?? 'expense'}'.toLowerCase() != 'income')
        .fold<double>(0.0, (sum, t) => sum + numVal(t['amount']));
    final limit = found.isEmpty
        ? 0.0
        : numVal(found.first['budget_amount'] ?? found.first['amount']);

    final accent = categoryColor(cat);
    return _panel(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration:
                    BoxDecoration(color: accent, shape: BoxShape.circle),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  cat,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              InkWell(
                onTap: () => _editBudget(cat, limit),
                child: Text(
                  found.isEmpty ? 'Set limit' : 'Edit limit',
                  style: TextStyle(
                    color: purple,
                    fontSize: 10,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (limit <= 0)
            Text(
              'No budget set — set a limit to track spending.',
              style: TextStyle(
                  color: muted, fontSize: 11, fontStyle: FontStyle.italic),
            )
          else ...[
            Text('${amount(spent)} of ${amount(limit)}',
                style: TextStyle(color: muted, fontSize: 11)),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: (spent / limit).clamp(0.0, 1.0),
                minHeight: 6,
                backgroundColor: Colors.white12,
                valueColor: AlwaysStoppedAnimation(spent > limit ? red : green),
              ),
            ),
          ],
        ],
      ),
      accent: accent,
    );
  }

  Widget _cashFlow() => ListView(padding: const EdgeInsets.all(18), children: [
        _panel(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('MONTHLY CASH FLOW â€” INCOME VS EXPENSES', style: _eyebrow()),
          const SizedBox(height: 18),
          SizedBox(height: EllyPageSizing.chartHeight(context, fraction: .21, min: 150, max: 220), child: _cashFlowChart()),
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 16,
            runSpacing: 8,
            children: [
              _legend(green, 'Income'),
              _legend(red, 'Expenses'),
              _legend(purple, 'Balance'),
            ],
          )
        ])),
        const SizedBox(height: 8),
        _panel(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('RUNNING BALANCE', style: _eyebrow()),
          const SizedBox(height: 16),
          if (tx.isEmpty)
            Text('No transaction history to plot.',
                style: TextStyle(color: muted, fontSize: 12))
          else
            SizedBox(height: EllyPageSizing.chartHeight(context, fraction: .18, min: 130, max: 190), child: _runningBalanceChart()),
        ])),
        _empty(
            'The available summary endpoint provides current totals, not a full monthly history. These charts visualize the available transaction records and totals; they are not a forecast.')
      ]);

  Widget _cashFlowChart() {
    final income = numVal(summary['income']);
    final expenses = numVal(summary['expenses']);
    final maxValue = [income, expenses, 1.0].reduce((a, b) => a > b ? a : b);
    return LayoutBuilder(
        builder: (context, box) => Stack(children: [
              Positioned.fill(
                  child: CustomPaint(
                      painter: _GridPainter(
                          lineColor: Colors.white.withValues(alpha: .09),
                          lines: 4))),
              Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Expanded(child: _chartBar('Income', income, maxValue, green)),
                Expanded(child: _chartBar('Expenses', expenses, maxValue, red)),
                Expanded(
                    child: _chartBar('Net balance',
                        numVal(summary['net_cash_flow']), maxValue, purple,
                        allowNegative: true)),
              ]),
            ]));
  }

  Widget _chartBar(String label, double value, double maxValue, Color color,
      {bool allowNegative = false}) {
    final h = (value.abs() / maxValue * 135).clamp(3.0, 135.0);
    return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
          Text(money(value),
              style: TextStyle(
                  color: color, fontSize: 11, fontWeight: FontWeight.w700)),
          const SizedBox(height: 7),
          Container(
              height: h,
              width: 34,
              decoration: BoxDecoration(
                  color: color, borderRadius: BorderRadius.circular(5))),
          const SizedBox(height: 8),
          Text(label,
              textAlign: TextAlign.center,
              style: TextStyle(color: muted, fontSize: 10)),
        ]));
  }

  Widget _runningBalanceChart() {
    final ordered = tx.toList()
      ..sort((a, b) => '${a['date'] ?? ''}'.compareTo('${b['date'] ?? ''}'));
    double balance = 0;
    final values = <double>[];
    for (final item in ordered) {
      final isIncome = '${item['type'] ?? 'expense'}'.toLowerCase() == 'income';
      balance += isIncome ? numVal(item['amount']) : -numVal(item['amount']);
      values.add(balance);
    }
    return Column(children: [
      Expanded(
          child: CustomPaint(
              painter: _LineChartPainter(
                  values: values,
                  lineColor: purple,
                  gridColor: Colors.white.withValues(alpha: .10),
                  pointColor: const Color(0xFFFF8CC6)),
              child: const SizedBox.expand())),
      const SizedBox(height: 8),
      Text(
          '${ordered.length} transaction point(s) Â· ending balance ${money(balance)}',
          style: TextStyle(color: muted, fontSize: 10)),
    ]);
  }

  Widget _legend(Color color, String label) => Row(children: [
        Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 5),
        Text(label, style: TextStyle(color: color, fontSize: 11))
      ]);

  Widget _insights() => ListView(padding: const EdgeInsets.all(18), children: [
        _panel(Row(children: [
          Expanded(child: Text('ELLY INSIGHTS', style: _eyebrow())),
          Icon(Icons.keyboard_arrow_up, color: muted, size: 18)
        ])),
        const SizedBox(height: 8),
        _panel(Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(insights.isEmpty ? Icons.check_circle : Icons.auto_awesome,
              color: insights.isEmpty ? green : purple, size: 20),
          const SizedBox(width: 12),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(
                    insights.isEmpty
                        ? 'Everything looks healthy'
                        : 'Insights for your finances',
                    style: TextStyle(
                        color: insights.isEmpty ? green : purple,
                        fontWeight: FontWeight.w700,
                        fontSize: 13)),
                const SizedBox(height: 5),
                Text(
                    insights.isEmpty
                        ? 'No insight alerts were returned for this period.'
                        : 'Review the following recommendations based on your current transactions.',
                    style: TextStyle(color: muted, fontSize: 12))
              ]))
        ])),
        const SizedBox(height: 12),
        _sectionTitle('ACTIVE RULES'),
        _panel(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          for (final rule in [
            'Overspending â€” category exceeds monthly budget',
            'Risk Zone â€” total expenses exceed total income',
            'Spending Spike â€” category up >30% vs prior month'
          ])
            Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(children: [
                  Icon(
                      rule.startsWith('Spending')
                          ? Icons.warning_amber
                          : Icons.remove_circle,
                      color: rule.startsWith('Spending')
                          ? const Color(0xFFFFC857)
                          : red,
                      size: 14),
                  const SizedBox(width: 8),
                  Expanded(
                      child: Text(rule,
                          style: TextStyle(color: muted, fontSize: 11)))
                ]))
        ])),
        const SizedBox(height: 10),
        if (insights.isNotEmpty)
          ...insights.map((s) => _panel(
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Icon(Icons.arrow_forward, color: purple, size: 16),
                const SizedBox(width: 9),
                Expanded(
                    child: Text(s,
                        style: const TextStyle(
                            color: Colors.white, fontSize: 12, height: 1.45)))
              ]))),
      ]);
  Widget _goals() => ListView(padding: const EdgeInsets.all(18), children: [
        Row(children: [
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                const Text('Financial Goals',
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 15)),
                const SizedBox(height: 4),
                Text('${goals.length} saved goal(s)',
                    style: TextStyle(color: muted, fontSize: 12))
              ])),
          _actionButton('+ Add Goal', _addGoal)
        ]),
        const SizedBox(height: 18),
        if (goals.isEmpty)
          _notice(
              Icons.flag_outlined,
              'Set a financial goal to get started',
              'Track a savings target or net-worth milestone. Your goal will be saved to the backend.',
              null,
              null)
        else
          ...goals.map((g) {
            final target = numVal(g['target_amount']);
            final current = numVal(g['current_amount']);
            final double progress = target <= 0
                ? 0.0
                : (current / target).clamp(0.0, 1.0).toDouble();
            return _panel(
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(
                    child: Text('${g['title']}',
                        style: const TextStyle(
                            color: Colors.white, fontWeight: FontWeight.w700))),
                IconButton(
                    onPressed: () => _deleteGoal('${g['id']}'),
                    icon: Icon(Icons.delete_outline, color: red, size: 18))
              ]),
              const SizedBox(height: 6),
              Text(
                  '${amount(current)} of ${amount(target)} Â· ${((progress) * 100).toStringAsFixed(0)}%',
                  style: TextStyle(color: muted, fontSize: 11)),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                  value: progress,
                  backgroundColor: Colors.white12,
                  color: green)
            ]));
          })
      ]);

  Widget _categoryPanel() =>
      _panel(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('SPENDING BY CATEGORY', style: _eyebrow()),
        const SizedBox(height: 20),
        if (tx
            .where((t) => '${t['type'] ?? 'expense'}'.toLowerCase() != 'income')
            .isEmpty)
          SizedBox(
              height: EllyPageSizing.chartHeight(context, fraction: .12, min: 88, max: 112),
              child: Center(
                  child: Text('No expense categories yet.',
                      style: TextStyle(color: muted, fontSize: 12))))
        else
          ..._categoryRows()
      ]));
  List<Widget> _categoryRows() {
    final totals = <String, double>{};
    for (final transaction in tx.where(
      (t) => '${t['type'] ?? 'expense'}'.toLowerCase() != 'income',
    )) {
      final category = '${transaction['category'] ?? 'Other'}';
      totals[category] =
          (totals[category] ?? 0.0) + numVal(transaction['amount']);
    }

    final total = totals.values.fold<double>(0.0, (a, b) => a + b);
    return totals.entries.map<Widget>((entry) {
      final ratio = total == 0 ? 0.0 : entry.value / total;
      final accent = categoryColor(entry.key);
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                entry.key,
                style: const TextStyle(color: Colors.white, fontSize: 12),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Text('${(ratio * 100).toStringAsFixed(0)}%',
                style: TextStyle(color: muted, fontSize: 11)),
            const SizedBox(width: 10),
            SizedBox(
              width: 70,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(5),
                child: LinearProgressIndicator(
                  value: ratio,
                  minHeight: 7,
                  backgroundColor: Colors.white12,
                  valueColor: AlwaysStoppedAnimation(accent),
                ),
              ),
            ),
          ],
        ),
      );
    }).toList();
  }

  Widget _healthPanel() {
    final income = numVal(summary['income']);
    final expenses = numVal(summary['expenses']);
    final score = income <= 0
        ? (expenses > 0 ? 25 : 70)
        : ((100 * (1 - expenses / income)).clamp(0, 100)).round();
    final healthy = score >= 60;
    final indicator = SizedBox(
      width: 72,
      height: EllyPageSizing.chartHeight(context, fraction: .075, min: 60, max: 72),
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircularProgressIndicator(
            value: score / 100,
            strokeWidth: 6,
            backgroundColor: Colors.white12,
            valueColor: AlwaysStoppedAnimation(healthy ? green : red),
          ),
          Text(
            score >= 60
                ? 'B'
                : score >= 40
                    ? 'C'
                    : 'F',
            style: TextStyle(
              color: healthy ? green : red,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          healthy ? 'Looking Healthy' : 'Needs Work',
          style: TextStyle(
            color: healthy ? green : red,
            fontSize: 17,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 7),
        Text(
          expenses > income
              ? 'Spending is outpacing income. Review your expenses.'
              : 'Review your savings rate and budget progress.',
          style: TextStyle(color: muted, fontSize: 11, height: 1.4),
        ),
      ],
    );

    return _panel(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('FINANCIAL HEALTH', style: _eyebrow()),
          const SizedBox(height: 18),
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 280) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [indicator, const SizedBox(height: 12), details],
                );
              }
              return Row(
                children: [
                  indicator,
                  const SizedBox(width: 16),
                  Expanded(child: details),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _metric(String label, String value, Color color) => _panel(
      SizedBox(
          width: double.infinity,
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(label, style: _eyebrow()),
                const SizedBox(height: 10),
                Text(value,
                    style: TextStyle(
                        color: color,
                        fontSize: 24,
                        fontWeight: FontWeight.w800),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis)
              ])),
      accent: color);
  Widget _transactionRow(Map<String, dynamic> t) => _panel(Row(children: [
        Icon(
            '${t['type'] ?? 'expense'}'.toLowerCase() == 'income'
                ? Icons.south_west
                : Icons.north_east,
            color: '${t['type'] ?? 'expense'}'.toLowerCase() == 'income'
                ? green
                : red,
            size: 18),
        const SizedBox(width: 10),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('${t['description'] ?? 'Transaction'}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 3),
          Text('${t['date'] ?? ''} Â· ${t['category'] ?? 'Uncategorised'}',
              style: TextStyle(color: muted, fontSize: 10))
        ])),
        Text(amount(t['amount']),
            style: TextStyle(
                color: '${t['type'] ?? 'expense'}'.toLowerCase() == 'income'
                    ? green
                    : red,
                fontSize: 12,
                fontWeight: FontWeight.w700))
      ]));
  Widget _notice(IconData icon, String title, String body, String? action,
          VoidCallback? onAction) =>
      _panel(
        LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 420;
            final content = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(icon, size: 20, color: purple),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        title,
                        softWrap: true,
                        style: TextStyle(
                            color: purple,
                            fontSize: 13,
                            fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 7),
                Text(body,
                    softWrap: true,
                    style: TextStyle(color: muted, fontSize: 11, height: 1.4)),
                if (action != null) ...[
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                      onPressed: onAction,
                      style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 6)),
                      child: Text(action,
                          softWrap: true,
                          style: TextStyle(
                              color: purple,
                              fontSize: 11,
                              fontWeight: FontWeight.w700)),
                    ),
                  ),
                ],
              ],
            );
            if (compact) return content;
            return Row(children: [Expanded(child: content)]);
          },
        ),
      );
  Widget _panel(Widget child, {Color? accent}) => Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: surface,
          // Border.all is intentionally uniform: Flutter cannot paint a rounded
          // border when its individual sides have different colors.
          border: Border.all(color: Colors.white.withValues(alpha: .08)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(11),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (accent != null) Container(height: 3, color: accent),
              Padding(padding: const EdgeInsets.all(15), child: child),
            ],
          ),
        ),
      );
  Widget _empty(String s) => _panel(
      Text(s, style: TextStyle(color: muted, fontSize: 12, height: 1.45)));
  Widget _sectionTitle(String s) => Padding(
      padding: const EdgeInsets.only(bottom: 10, top: 4),
      child: Text(s, style: _eyebrow()));
  TextStyle _eyebrow() => TextStyle(
      color: muted,
      fontSize: 10,
      letterSpacing: .7,
      fontWeight: FontWeight.w800);
  Widget _pill(String s) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white12)),
      child: Text(s, style: TextStyle(color: purple, fontSize: 10)));
  Widget _actionButton(String s, VoidCallback onTap) => ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
          backgroundColor: purple,
          foregroundColor: const Color(0xFF211633),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          elevation: 0,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
      child: Text(s,
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
          textAlign: TextAlign.center));
  Widget _outlineButton(String s, VoidCallback onTap) => OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
          foregroundColor: purple,
          side: BorderSide(color: purple.withValues(alpha: .35)),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
      child: Text(s,
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700)));
  InputDecoration _inputDecoration(String hint, IconData icon) =>
      InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: muted, fontSize: 11),
          prefixIcon: Icon(icon, size: 16, color: muted),
          filled: true,
          fillColor: surface,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide:
                  BorderSide(color: Colors.white.withValues(alpha: .1))),
          enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide:
                  BorderSide(color: Colors.white.withValues(alpha: .1))));
  Widget _errorView() => Center(
      child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.cloud_off, color: Colors.orangeAccent, size: 32),
            const SizedBox(height: 10),
            const Text('Could not load Personal Finance',
                style: TextStyle(
                    color: Colors.white, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text(error!,
                textAlign: TextAlign.center,
                style: TextStyle(color: muted, fontSize: 12)),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: load, child: const Text('Retry'))
          ])));
  Future<void> _addTransaction() async {
    final desc = TextEditingController();
    final amountCtrl = TextEditingController();
    final category = TextEditingController(text: 'Uncategorised');
    String type = 'expense';
    DateTime date = DateTime.now();
    final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => StatefulBuilder(
            builder: (ctx, setD) => AlertDialog(
                    backgroundColor: surface,
                    title: const Text('Add transaction',
                        style: TextStyle(color: Colors.white)),
                    content: SingleChildScrollView(
                        child:
                            Column(mainAxisSize: MainAxisSize.min, children: [
                      TextField(
                          controller: desc,
                          style: const TextStyle(color: Colors.white),
                          decoration:
                              _inputDecoration('Description', Icons.notes)),
                      const SizedBox(height: 10),
                      TextField(
                          controller: amountCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          style: const TextStyle(color: Colors.white),
                          decoration:
                              _inputDecoration('Amount', Icons.attach_money)),
                      const SizedBox(height: 10),
                      TextField(
                          controller: category,
                          style: const TextStyle(color: Colors.white),
                          decoration:
                              _inputDecoration('Category', Icons.category)),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<String>(
                          initialValue: type,
                          dropdownColor: surface,
                          style: const TextStyle(color: Colors.white),
                          items: const [
                            DropdownMenuItem(
                                value: 'expense', child: Text('Expense')),
                            DropdownMenuItem(
                                value: 'income', child: Text('Income')),
                            DropdownMenuItem(
                                value: 'transfer', child: Text('Transfer'))
                          ],
                          onChanged: (v) => setD(() => type = v ?? 'expense')),
                      TextButton(
                          onPressed: () async {
                            final d = await showDatePicker(
                                context: ctx,
                                initialDate: date,
                                firstDate: DateTime(2000),
                                lastDate: DateTime(2100));
                            if (d != null) setD(() => date = d);
                          },
                          child: Text(
                              'Date: ${date.toIso8601String().substring(0, 10)}',
                              style: TextStyle(color: purple)))
                    ])),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(ctx, false),
                          child: const Text('Cancel')),
                      ElevatedButton(
                          onPressed: () => Navigator.pop(ctx, true),
                          child: const Text('Save'))
                    ])));
    if (ok != true) return;
    final value = double.tryParse(amountCtrl.text.trim());
    if (desc.text.trim().isEmpty || value == null || value <= 0) {
      _showMessage('Enter a description and a positive amount.');
      return;
    }
    try {
      final r = await http.post(Uri.parse('$apiBase/pf/transactions'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'date': date.toIso8601String().substring(0, 10),
            'description': desc.text.trim(),
            'amount': value,
            'type': type,
            'category': category.text.trim()
          }));
      if (r.statusCode < 200 || r.statusCode >= 300) throw Exception(r.body);
      await load();
      _showMessage('Transaction saved.');
    } catch (e) {
      _showMessage('Could not save transaction: $e');
    }
  }

  Future<void> _deleteTransaction(String id) async {
    try {
      final r = await http.delete(Uri.parse('$apiBase/pf/transactions/$id'));
      if (r.statusCode < 200 || r.statusCode >= 300) throw Exception(r.body);
      await load();
    } catch (e) {
      _showMessage('Could not delete transaction: $e');
    }
  }

  Future<void> _editBudget(String category, double existing) async {
    final ctrl = TextEditingController(
        text: existing > 0 ? existing.toStringAsFixed(2) : '');
    final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
                backgroundColor: surface,
                title: Text('Budget Â· $category',
                    style: const TextStyle(color: Colors.white)),
                content: TextField(
                    controller: ctrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    style: const TextStyle(color: Colors.white),
                    decoration: _inputDecoration(
                        'Monthly limit', Icons.account_balance_wallet)),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: const Text('Cancel')),
                  ElevatedButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      child: const Text('Save'))
                ]));
    if (ok != true) return;
    final value = double.tryParse(ctrl.text.trim());
    if (value == null || value <= 0) {
      _showMessage('Enter a positive budget amount.');
      return;
    }
    try {
      final r = await http.post(Uri.parse('$apiBase/pf/budgets'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'category': category,
            'budget_amount': value,
            'period': 'monthly'
          }));
      if (r.statusCode < 200 || r.statusCode >= 300) throw Exception(r.body);
      await load();
      _showMessage('Budget saved.');
    } catch (e) {
      _showMessage('Could not save budget: $e');
    }
  }

  Future<void> _addGoal() async {
    final title = TextEditingController();
    final target = TextEditingController();
    final current = TextEditingController(text: '0');
    final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
                backgroundColor: surface,
                title: const Text('Add financial goal',
                    style: TextStyle(color: Colors.white)),
                content: Column(mainAxisSize: MainAxisSize.min, children: [
                  TextField(
                      controller: title,
                      style: const TextStyle(color: Colors.white),
                      decoration: _inputDecoration('Goal name', Icons.flag)),
                  const SizedBox(height: 10),
                  TextField(
                      controller: target,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      style: const TextStyle(color: Colors.white),
                      decoration:
                          _inputDecoration('Target amount', Icons.savings)),
                  const SizedBox(height: 10),
                  TextField(
                      controller: current,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      style: const TextStyle(color: Colors.white),
                      decoration: _inputDecoration(
                          'Current saved amount', Icons.account_balance))
                ]),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: const Text('Cancel')),
                  ElevatedButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      child: const Text('Save'))
                ]));
    if (ok != true) return;
    final goalTarget = double.tryParse(target.text.trim());
    final goalCurrent = double.tryParse(current.text.trim()) ?? 0;
    if (title.text.trim().isEmpty ||
        goalTarget == null ||
        goalTarget <= 0 ||
        goalCurrent < 0) {
      _showMessage('Enter a goal name and valid amounts.');
      return;
    }
    try {
      final r = await http.post(Uri.parse('$apiBase/pf/goals'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'title': title.text.trim(),
            'target_amount': goalTarget,
            'current_amount': goalCurrent
          }));
      if (r.statusCode < 200 || r.statusCode >= 300) throw Exception(r.body);
      await load();
      _showMessage('Goal saved.');
    } catch (e) {
      _showMessage('Could not save goal: $e');
    }
  }

  Future<void> _deleteGoal(String id) async {
    try {
      final r = await http.delete(Uri.parse('$apiBase/pf/goals/$id'));
      if (r.statusCode < 200 || r.statusCode >= 300) throw Exception(r.body);
      await load();
    } catch (e) {
      _showMessage('Could not delete goal: $e');
    }
  }

  Future<void> _importCsv() async {
    final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv', 'xlsx', 'xls'],
        withData: true);
    if (result.isEmpty) return;
    final file = result.single;
    final bytes = await file.readAsBytes();
    if (bytes.isEmpty) {
      _showMessage('Could not read the selected file.');
      return;
    }
    try {
      final req = http.MultipartRequest(
          'POST', Uri.parse('$apiBase/pf/transactions/upload'));
      req.files.add(
          http.MultipartFile.fromBytes('file', bytes, filename: file.name));
      final streamed = await req.send();
      final response = await http.Response.fromStream(streamed);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(response.body);
      }
      await load();
      _showMessage(
          'Import complete: ${jsonDecode(response.body)['imported_count'] ?? 0} transactions.');
    } catch (e) {
      _showMessage('Import failed: $e');
    }
  }

  Widget _askEllyPanel() => Container(
        decoration: BoxDecoration(
            border: Border(
                left: BorderSide(color: Colors.white.withValues(alpha: .10)))),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Padding(
              padding: const EdgeInsets.fromLTRB(14, 16, 14, 10),
              child: Text('ASK ELLY', style: _eyebrow())),
          Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: TextField(
                controller: chatController,
                minLines: 2,
                maxLines: 4,
                style: const TextStyle(color: Colors.white, fontSize: 12),
                decoration: _inputDecoration(
                    'Ask about your financial outlook...',
                    Icons.chat_bubble_outline),
                onSubmitted: (_) => _sendFinanceQuestion(),
              )),
          Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: SizedBox(
                  height: 36,
                  child: ElevatedButton(
                    onPressed: sendingChat ? null : _sendFinanceQuestion,
                    style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF39284F),
                        foregroundColor: purple,
                        elevation: 0),
                    child: sendingChat
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2))
                        : const Text('Ask Elly',
                            style: TextStyle(
                                fontSize: 11, fontWeight: FontWeight.w700)),
                  ))),
          Divider(color: Colors.white.withValues(alpha: .10), height: 1),
          Padding(
              padding: const EdgeInsets.all(12),
              child: Text('ELLY SUGGESTIONS', style: _eyebrow())),
          Expanded(
            child: chatMessages.isEmpty
                ? ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    children: [
                        _suggestion(
                            'Import your bank statement to get AI-powered category insights.'),
                        _suggestion(
                            'Set budgets for each category to track overspending.'),
                        _suggestion(
                            'Review Cash Flow to spot income and expense trends.'),
                      ])
                : ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    children: [
                        for (final m in chatMessages)
                          _panel(Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(m['role'] == 'user' ? 'YOU' : 'ELLY',
                                    style: _eyebrow()),
                                const SizedBox(height: 6),
                                Text(m['text'] ?? '',
                                    style: TextStyle(
                                        color: m['role'] == 'user'
                                            ? purple
                                            : Colors.white,
                                        fontSize: 11,
                                        height: 1.45))
                              ]))
                      ]),
          ),
        ]),
      );

  void _openAskElly() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: surface,
      builder: (sheetContext) {
        final media = MediaQuery.of(sheetContext);
        final availableHeight = (media.size.height - media.viewInsets.bottom)
            .clamp(240.0, media.size.height);
        return Padding(
          padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
          child: SizedBox(
            height: availableHeight * .82,
            child: _askEllyPanel(),
          ),
        );
      },
    );
  }

  Widget _suggestion(String text) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
          onTap: () {
            chatController.text = text;
            _sendFinanceQuestion();
          },
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('â†’ ', style: TextStyle(color: purple, fontSize: 12)),
            Expanded(
                child: Text(text,
                    style: TextStyle(color: muted, fontSize: 11, height: 1.5)))
          ])));

  Future<void> _sendFinanceQuestion() async {
    final question = chatController.text.trim();
    if (question.isEmpty || sendingChat) return;
    setState(() {
      sendingChat = true;
      chatMessages.add({'role': 'user', 'text': question});
    });
    chatController.clear();
    try {
      final response = await http
          .post(Uri.parse('$apiBase/pf/ai-insights'),
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode({
                'question': question,
                'conversation_id': 'flutter-personal-finance',
                'income': numVal(summary['income']),
                'expenses': numVal(summary['expenses']),
                'net_cash_flow': numVal(summary['net_cash_flow']),
                'savings_rate': numVal(summary['savings_rate']),
                'transactions': tx.take(30).toList(),
                'budgets': budgets,
              }))
          .timeout(const Duration(seconds: 45));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception('HTTP ${response.statusCode}: ${response.body}');
      }
      final decoded = jsonDecode(response.body);
      final answer = _financeAnswerText(decoded);
      if (mounted) {
        setState(() => chatMessages.add({'role': 'elly', 'text': answer}));
      }
    } catch (e) {
      if (mounted) {
        setState(() => chatMessages.add({
              'role': 'elly',
              'text':
                  'I could not answer right now. Please check the backend connection and try again. Details: $e'
            }));
      }
    } finally {
      if (mounted) setState(() => sendingChat = false);
    }
  }

  String _financeAnswerText(dynamic decoded) {
    if (decoded is! Map) return decoded.toString();

    final answer =
        (decoded['answer'] ?? decoded['response'] ?? decoded['message'] ?? '')
            .toString()
            .trim();
    final parts = <String>[];
    if (answer.isNotEmpty) parts.add(answer);

    final insights = decoded['supporting_insights'];
    if (insights is List && insights.isNotEmpty) {
      parts.add(
          'What I noticed:\n${insights.map((item) => 'â€¢ $item').join('\n')}');
    }

    final actions = decoded['recommended_actions'];
    if (actions is List && actions.isNotEmpty) {
      parts.add(
          'Suggested next steps:\n${actions.asMap().entries.map((entry) => '${entry.key + 1}. ${entry.value}').join('\n')}');
    }

    final summaryText = (decoded['summary'] ?? '').toString().trim();
    if (answer.isEmpty && summaryText.isNotEmpty) parts.add(summaryText);

    return parts.isEmpty ? decoded.toString() : parts.join('\n\n');
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}

class _GridPainter extends CustomPainter {
  final Color lineColor;
  final int lines;
  _GridPainter({required this.lineColor, this.lines = 4});
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = lineColor
      ..strokeWidth = 1;
    for (var i = 0; i <= lines; i++) {
      final y = size.height * i / lines;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _GridPainter oldDelegate) =>
      oldDelegate.lineColor != lineColor || oldDelegate.lines != lines;
}

class _LineChartPainter extends CustomPainter {
  final List<double> values;
  final Color lineColor;
  final Color gridColor;
  final Color pointColor;
  _LineChartPainter(
      {required this.values,
      required this.lineColor,
      required this.gridColor,
      required this.pointColor});
  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    for (var i = 0; i <= 4; i++) {
      final y = size.height * i / 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    if (values.isEmpty) return;
    final minValue = values.reduce((a, b) => a < b ? a : b);
    final maxValue = values.reduce((a, b) => a > b ? a : b);
    final range =
        (maxValue - minValue).abs() < 0.001 ? 1.0 : maxValue - minValue;
    final points = <Offset>[];
    for (var i = 0; i < values.length; i++) {
      final x = values.length == 1
          ? size.width / 2
          : i * size.width / (values.length - 1);
      final y = size.height -
          ((values[i] - minValue) / range) * (size.height * .82) -
          size.height * .09;
      points.add(Offset(x, y));
    }
    final line = Paint()
      ..color = lineColor
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    if (points.length == 1) {
      canvas.drawCircle(points.first, 4, Paint()..color = pointColor);
    } else {
      final path = Path()..moveTo(points.first.dx, points.first.dy);
      for (final point in points.skip(1)) {
        path.lineTo(point.dx, point.dy);
      }
      canvas.drawPath(path, line);
      for (final point in points) {
        canvas.drawCircle(point, 3.5, Paint()..color = pointColor);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _LineChartPainter oldDelegate) =>
      oldDelegate.values != values ||
      oldDelegate.lineColor != lineColor ||
      oldDelegate.gridColor != gridColor;
}
