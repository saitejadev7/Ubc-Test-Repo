import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../core/api.dart';
import '../core/theme.dart';

class RevenueTrackingPage extends StatefulWidget {
  const RevenueTrackingPage({super.key, this.onAskElly});
  final VoidCallback? onAskElly;
  @override
  State<RevenueTrackingPage> createState() => _RevenueTrackingPageState();
}

class _RevenueTrackingPageState extends State<RevenueTrackingPage> {
  Map<String, dynamic> data = {};
  List<Map<String, dynamic>> entries = [];
  bool loading = true;
  String? error;
  String filter = 'All';

  @override
  void initState() { super.initState(); load(); }

  Future<void> load() async {
    setState(() { loading = true; error = null; });
    try {
      final responses = await Future.wait([
        http.get(Uri.parse('$apiBase/revenue/dashboard')),
        http.get(Uri.parse('$apiBase/revenue/entries')),
      ]).timeout(const Duration(seconds: 20));
      for (final r in responses) { if (r.statusCode != 200) throw Exception('HTTP ${r.statusCode}: ${r.body}'); }
      final nextData = Map<String, dynamic>.from(jsonDecode(responses[0].body));
      final nextEntries = (jsonDecode(responses[1].body) as List).map((e) => Map<String, dynamic>.from(e)).toList();
      if (mounted) setState(() { data = nextData; entries = nextEntries; loading = false; });
    } catch (e) { if (mounted) setState(() { error = '$e'; loading = false; }); }
  }

  double n(dynamic v) => v is num ? v.toDouble() : double.tryParse('$v') ?? 0;
  String money(dynamic v) {
    final value = n(v);
    if (value.abs() >= 1000000) return '\$${(value / 1000000).toStringAsFixed(1)}m';
    if (value.abs() >= 1000) return '\$${(value / 1000).toStringAsFixed(1)}k';
    return '\$${value.toStringAsFixed(0)}';
  }

  Future<void> importCsv() async {
    final picked = await FilePicker.pickFiles(type: FileType.custom, allowedExtensions: const ['csv'], withData: true);
    if (picked.isEmpty) return;
    final file = picked.single;
    final Uint8List bytes = await file.readAsBytes();
    if (bytes.isEmpty) { message('Could not read the selected CSV file.'); return; }
    try {
      final request = http.MultipartRequest('POST', Uri.parse('$apiBase/revenue/import'))..files.add(http.MultipartFile.fromBytes('file', bytes, filename: file.name));
      final response = await request.send();
      final body = await response.stream.bytesToString();
      if (response.statusCode < 200 || response.statusCode >= 300) throw Exception(body);
      final count = jsonDecode(body)['imported'] ?? 0;
      message('Imported $count revenue records.');
      await load();
    } catch (e) { message('Import failed: $e'); }
  }

  void message(String value) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value))); }

  Future<void> addEntry() async {
    final form = GlobalKey<FormState>();
    final client = TextEditingController(), service = TextEditingController(), description = TextEditingController(), amount = TextEditingController();
    String source = 'Manual', status = 'collected';
    bool recurring = false;
    final result = await showDialog<bool>(context: context, builder: (dialogContext) => StatefulBuilder(builder: (context, setModal) => AlertDialog(
      backgroundColor: EW.bgRaise,
      title: Text('Add revenue', style: EW.t(18, weight: FontWeight.w700)),
      content: SizedBox(width: 440, child: Form(key: form, child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        _input(client, 'Client / customer'), _input(service, 'Service / product'), _input(description, 'Invoice or description'), _input(amount, 'Amount', number: true),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(value: source, decoration: const InputDecoration(labelText: 'Payment source'), items: const ['Manual','Stripe','PayPal','Bank','Cash','UPI','CSV import'].map((v) => DropdownMenuItem(value:v,child:Text(v))).toList(), onChanged:(v)=>setModal(()=>source=v??source)),
        DropdownButtonFormField<String>(value: status, decoration: const InputDecoration(labelText: 'Invoice status'), items: const [('collected','Collected'),('pending','Pending'),('overdue','Overdue')].map((v) => DropdownMenuItem(value:v.$1,child:Text(v.$2))).toList(), onChanged:(v)=>setModal(()=>status=v??status)),
        CheckboxListTile(value: recurring, onChanged:(v)=>setModal(()=>recurring=v??false), contentPadding: EdgeInsets.zero, title: const Text('Recurring revenue')),
      ])))),
      actions: [TextButton(onPressed:()=>Navigator.pop(dialogContext,false), child:const Text('Cancel')), FilledButton(onPressed:(){if(form.currentState!.validate()) Navigator.pop(dialogContext,true);},child:const Text('Save revenue'))],
    )));
    if (result != true) return;
    try {
      final response = await http.post(Uri.parse('$apiBase/revenue/entries'), headers:{'Content-Type':'application/json'}, body:jsonEncode({'client':client.text.trim(),'service':service.text.trim(),'description':description.text.trim(),'amount':double.parse(amount.text.replaceAll(',', '')),'source':source,'status':status,'recurring':recurring}));
      if (response.statusCode != 201) throw Exception(response.body);
      await load();
    } catch(e) { message('Could not save revenue: $e'); }
  }

  Widget _input(TextEditingController controller, String label, {bool number=false}) => Padding(padding: const EdgeInsets.only(bottom: 10), child: TextFormField(controller:controller, keyboardType:number?const TextInputType.numberWithOptions(decimal:true):TextInputType.text, decoration:InputDecoration(labelText:label), validator:(v){if((v??'').trim().isEmpty)return 'Required';if(number && double.tryParse(v!.replaceAll(',', ''))==null)return 'Enter a valid amount';return null;}));

  Widget _featureHeader() => Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(24, 18, 24, 15),
        decoration: BoxDecoration(
          color: EW.o(EW.primary, .045),
          border: const Border(bottom: BorderSide(color: EW.hair)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.payments_outlined, color: EW.primary, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Revenue Tracking',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: EW.t(18, weight: FontWeight.w700, color: EW.primary),
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: EW.o(EW.primary, .14),
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Text(
                    'FEATURE 4',
                    style: EW.t(9, weight: FontWeight.w800, color: EW.primary),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),
            Text(
              'Monitor collections, invoices, recurring income, and revenue trends.',
              style: EW.t(12, color: EW.fgMuted),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) => Container(
        color: EW.bgDeep,
        child: Column(
          children: [
            _featureHeader(),
            Expanded(
              child: loading
                  ? _loadingView()
                  : error != null
                      ? _errorView()
                      : RefreshIndicator(
                          onRefresh: load,
                          child: LayoutBuilder(builder: (context, box) {
                            final narrow = box.maxWidth < 900;
                            return ListView(
                              padding: EdgeInsets.all(narrow ? 16 : 28),
                              children: [
                                Wrap(
                                  alignment: WrapAlignment.end,
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    if (widget.onAskElly != null)
                                      OutlinedButton.icon(
                                        onPressed: widget.onAskElly,
                                        icon: const Icon(Icons.auto_awesome, size: 17),
                                        label: const Text('Ask Elly'),
                                      ),
                                    OutlinedButton.icon(
                                      onPressed: importCsv,
                                      icon: const Icon(Icons.upload_file_outlined, size: 17),
                                      label: const Text('Import CSV'),
                                    ),
                                    FilledButton.icon(
                                      onPressed: addEntry,
                                      icon: const Icon(Icons.add, size: 17),
                                      label: const Text('Add revenue'),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 22),
                                Wrap(
                                  spacing: 12,
                                  runSpacing: 12,
                                  children: [
                                    _kpi('Gross revenue', money(data['gross_revenue']), Icons.account_balance_wallet_outlined, 'All recorded revenue', box.maxWidth),
                                    _kpi('Net revenue', money(data['net_revenue']), Icons.receipt_long_outlined, 'Revenue collected after invoice status', box.maxWidth),
                                    _kpi('Collected', money(data['collected_revenue']), Icons.check_circle_outline, '${data['month_label'] ?? 'This month'}: ${money(data['month_revenue'])}', box.maxWidth),
                                    _kpi('Outstanding', money(data['outstanding_revenue']), Icons.pending_actions, 'Pending and overdue invoices', box.maxWidth),
                                    _kpi('Monthly recurring', money(data['mrr']), Icons.autorenew, 'Active recurring entries', box.maxWidth),
                                    _kpi('Revenue growth', '${n(data['revenue_growth_pct']).toStringAsFixed(1)}%', Icons.trending_up, 'Compared with last month', box.maxWidth),
                                    _kpi('Average invoice', money(data['average_invoice_value']), Icons.receipt_outlined, 'Across recorded invoices', box.maxWidth),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                if (narrow) ...[
                                  _timeline(),
                                  const SizedBox(height: 14),
                                  _sources(),
                                ] else
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Expanded(flex: 3, child: _timeline()),
                                      const SizedBox(width: 14),
                                      Expanded(flex: 2, child: _sources()),
                                    ],
                                  ),
                                const SizedBox(height: 14),
                                if (narrow) ...[
                                  _breakdowns('Top clients', data['clients']),
                                  const SizedBox(height: 14),
                                  _breakdowns('Revenue by service', data['services']),
                                ] else
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Expanded(child: _breakdowns('Top clients', data['clients'])),
                                      const SizedBox(width: 14),
                                      Expanded(child: _breakdowns('Revenue by service', data['services'])),
                                    ],
                                  ),
                                const SizedBox(height: 14),
                                _insights(),
                                const SizedBox(height: 14),
                                _entriesTable(narrow),
                              ],
                            );
                          }),
                        ),
            ),
          ],
        ),
      );

  Widget _loadingView()=>Center(child:Column(mainAxisSize:MainAxisSize.min,children:[const CircularProgressIndicator(),if(widget.onAskElly!=null)...[const SizedBox(height:18),OutlinedButton.icon(onPressed:widget.onAskElly,icon:const Icon(Icons.auto_awesome,size:17),label:const Text('Ask Elly'))]]));
  Widget _errorView()=>Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:520),child:Column(mainAxisSize:MainAxisSize.min,children:[const Icon(Icons.cloud_off_outlined,size:42,color:EW.fgMuted),const SizedBox(height:14),Text('Revenue dashboard is unavailable',style:EW.t(18,weight:FontWeight.w700)),const SizedBox(height:8),Text(error!,textAlign:TextAlign.center,style:EW.t(12,color:EW.fgMuted)),const SizedBox(height:16),Wrap(alignment:WrapAlignment.center,spacing:8,children:[FilledButton(onPressed:load,child:const Text('Try again')),if(widget.onAskElly!=null)OutlinedButton.icon(onPressed:widget.onAskElly,icon:const Icon(Icons.auto_awesome,size:17),label:const Text('Ask Elly'))])])));

  Widget _kpi(String title,String value,IconData icon,String note,double width)=>SizedBox(width:(width<650?width-32:(width-88)/5).clamp(190,360).toDouble(),child:_panel(child:Row(children:[Container(width:40,height:40,decoration:BoxDecoration(color:EW.o(EW.primary,.14),borderRadius:BorderRadius.circular(12)),child:Icon(icon,size:19,color:EW.primary)),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:EW.t(11,color:EW.fgMuted)),const SizedBox(height:4),Text(value,style:EW.t(22,weight:FontWeight.w800)),const SizedBox(height:3),Text(note,overflow:TextOverflow.ellipsis,style:EW.t(10,color:EW.fgFaint))]))])));
  Widget _panel({required Widget child})=>Container(padding:const EdgeInsets.all(18),decoration:BoxDecoration(color:EW.bgRaise,border:Border.all(color:EW.hair),borderRadius:BorderRadius.circular(16)),child:child);

  Widget _timeline(){final points=(data['timeline'] as List? ?? []).cast<Map>(); final maxY=points.fold<double>(0,(m,p)=>m>n(p['revenue'])?m:n(p['revenue'])); return _panel(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('Revenue timeline',style:EW.t(15,weight:FontWeight.w700)),const SizedBox(height:3),Text('Collected revenue by month',style:EW.t(11,color:EW.fgMuted)),const SizedBox(height:18),SizedBox(height:210,child:points.isEmpty?Center(child:Text('Revenue history will appear here.',style:EW.t(12,color:EW.fgMuted))):LineChart(LineChartData(minY:0,maxY:maxY==0?1:maxY*1.2,gridData:FlGridData(show:true,drawVerticalLine:false,getDrawingHorizontalLine:(v)=>FlLine(color:EW.hair,strokeWidth:.7)),borderData:FlBorderData(show:false),titlesData:FlTitlesData(rightTitles:const AxisTitles(sideTitles:SideTitles(showTitles:false)),topTitles:const AxisTitles(sideTitles:SideTitles(showTitles:false)),leftTitles:AxisTitles(sideTitles:SideTitles(showTitles:true,reservedSize:48,interval:(maxY/4).clamp(1,double.infinity).toDouble(),getTitlesWidget:(v,m)=>Text(money(v),style:EW.t(9,color:EW.fgFaint)))),bottomTitles:AxisTitles(sideTitles:SideTitles(showTitles:true,reservedSize:28,interval:points.length>6?(points.length/5).ceilToDouble():1,getTitlesWidget:(v,m){final i=v.toInt();return i>=0&&i<points.length?Padding(padding:const EdgeInsets.only(top:8),child:Text('${points[i]['month']}'.substring(5),style:EW.t(9,color:EW.fgFaint))):const SizedBox();}))),lineBarsData:[LineChartBarData(isCurved:true,barWidth:3,color:EW.primary,dotData:FlDotData(show:points.length<9),belowBarData:BarAreaData(show:true,color:EW.o(EW.primary,.12)),spots:[for(var i=0;i<points.length;i++)FlSpot(i.toDouble(),n(points[i]['revenue']))])])))]));}

  Widget _sources(){final rows=(data['sources'] as List? ?? []).cast<Map>(); final colors=[EW.primary,const Color(0xFF65E99C),const Color(0xFFFFD34E),const Color(0xFF7DB8FF),const Color(0xFFF17BB8),const Color(0xFFC6A0F6)];return _panel(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('Revenue sources',style:EW.t(15,weight:FontWeight.w700)),const SizedBox(height:12),if(rows.isEmpty)Padding(padding:const EdgeInsets.all(22),child:Text('Add revenue to see source mix.',style:EW.t(12,color:EW.fgMuted)))else Row(children:[SizedBox(width:110,height:110,child:PieChart(PieChartData(sectionsSpace:3,centerSpaceRadius:28,sections:[for(var i=0;i<rows.length;i++)PieChartSectionData(value:n(rows[i]['amount']),color:colors[i%colors.length],radius:18,showTitle:false)]))),const SizedBox(width:15),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[for(var i=0;i<rows.take(5).length;i++)Padding(padding:const EdgeInsets.only(bottom:9),child:Row(children:[Container(width:8,height:8,decoration:BoxDecoration(color:colors[i%colors.length],shape:BoxShape.circle)),const SizedBox(width:7),Expanded(child:Text('${rows[i]['name']}',overflow:TextOverflow.ellipsis,style:EW.t(11))),Text(money(rows[i]['amount']),style:EW.t(10,color:EW.fgMuted))]))]))]) ]));}

  Widget _breakdowns(String title,dynamic values){final rows=(values as List? ?? []).cast<Map>();final max=rows.fold<double>(0,(m,r)=>m>n(r['amount'])?m:n(r['amount']));return _panel(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:EW.t(15,weight:FontWeight.w700)),const SizedBox(height:16),if(rows.isEmpty)Text('Your breakdown will appear here.',style:EW.t(12,color:EW.fgMuted))else for(final r in rows)Padding(padding:const EdgeInsets.only(bottom:13),child:Column(children:[Row(children:[Expanded(child:Text('${r['name']}',overflow:TextOverflow.ellipsis,style:EW.t(11))),Text(money(r['amount']),style:EW.t(11,weight:FontWeight.w600))]),const SizedBox(height:6),ClipRRect(borderRadius:BorderRadius.circular(5),child:LinearProgressIndicator(value:max==0?0:n(r['amount'])/max,minHeight:5,backgroundColor:EW.w(.07),color:EW.primary))]))]));}

  Widget _insights(){final insights=(data['insights'] as List? ?? []).map((e)=>'$e').toList(); return _panel(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Row(children:[Icon(Icons.auto_awesome_outlined,size:18,color:EW.primary),const SizedBox(width:8),Text('Revenue insights',style:EW.t(15,weight:FontWeight.w700))]),const SizedBox(height:12),for(final s in insights)Padding(padding:const EdgeInsets.only(bottom:8),child:Row(crossAxisAlignment:CrossAxisAlignment.start,children:[const Icon(Icons.arrow_right_alt,size:17,color:EW.primary),const SizedBox(width:6),Expanded(child:Text(s,style:EW.t(12,color:EW.fgMuted,height:1.5)))]))]));}

  Widget _entriesTable(bool narrow){final rows=entries.where((r)=>filter=='All'||'${r['status']}'.toLowerCase()==filter.toLowerCase()).toList();return _panel(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Row(children:[Expanded(child:Text('Invoices & payments',style:EW.t(15,weight:FontWeight.w700))),DropdownButton<String>(value:filter,items:const ['All','Collected','Pending','Overdue'].map((x)=>DropdownMenuItem(value:x,child:Text(x))).toList(),onChanged:(v)=>setState(()=>filter=v??'All'))]),const SizedBox(height:10),if(rows.isEmpty)Padding(padding:const EdgeInsets.all(16),child:Center(child:Text('No revenue records yet. Add an entry or import a CSV.',style:EW.t(12,color:EW.fgMuted))))else for(final row in rows)Container(padding:const EdgeInsets.symmetric(vertical:11),decoration:const BoxDecoration(border:Border(bottom:BorderSide(color:EW.hair))),child:Row(children:[Expanded(flex:3,child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('${row['client']}',style:EW.t(12,weight:FontWeight.w600)),Text(narrow?'${row['service']} · ${row['occurred_on']}':'${row['description']} · ${row['service']} · ${row['occurred_on']}',overflow:TextOverflow.ellipsis,style:EW.t(10,color:EW.fgFaint))])),Expanded(child:Text('${row['source']}',style:EW.t(11,color:EW.fgMuted))),_statusBadge('${row['status']}'),const SizedBox(width:12),Text(money(row['amount']),style:EW.t(12,weight:FontWeight.w700)),IconButton(tooltip:'Delete entry',onPressed:()=>_delete(row),icon:const Icon(Icons.delete_outline,size:17))]))]));}

  Widget _statusBadge(String rawStatus){final status=rawStatus.toLowerCase();final Color color=status=='collected'?const Color(0xFF65E99C):status=='overdue'?EW.danger:const Color(0xFFFFD34E);return Container(padding:const EdgeInsets.symmetric(horizontal:9,vertical:5),decoration:BoxDecoration(color:EW.o(color,.12),borderRadius:BorderRadius.circular(20)),child:Text(status,style:EW.t(10,color:color)));}

  Future<void> _delete(Map<String,dynamic> row) async {try{final r=await http.delete(Uri.parse('$apiBase/revenue/entries/${row['id']}'));if(r.statusCode!=200)throw Exception(r.body);await load();}catch(e){message('Could not delete entry: $e');}}
}
