import 'dart:convert';
import 'dart:io';
import 'package:file_selector/file_selector.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const ThaalBookApp());

class ThaalBookApp extends StatelessWidget {
  const ThaalBookApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'ThaalBook',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF137A63),
        brightness: Brightness.dark,
      ),
      useMaterial3: true,
      scaffoldBackgroundColor: const Color(0xFF101A17),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF101A17),
        foregroundColor: Color(0xFFE7F0EC),
        elevation: 0,
        centerTitle: false,
      ),
    ),
    home: const DaybookPage(),
  );
}

class Bill {
  Bill({required this.number, required this.amount, required this.mode, required this.time,
    this.status = 'Pending', this.cancelReason = ''});
  final String number;
  final double amount;
  final String mode;
  final String time;
  String status;
  String cancelReason;
  Map<String, dynamic> toJson() => {'number': number, 'amount': amount, 'mode': mode,
    'time': time, 'status': status, 'cancelReason': cancelReason};
  factory Bill.fromJson(Map<String, dynamic> j) => Bill(
    number: j['number'], amount: (j['amount'] as num).toDouble(), mode: j['mode'],
    time: j['time'], status: j['status'] ?? 'Pending', cancelReason: j['cancelReason'] ?? '');
}

class DaybookPage extends StatefulWidget {
  const DaybookPage({super.key});
  @override
  State<DaybookPage> createState() => _DaybookPageState();
}

class _DaybookPageState extends State<DaybookPage> {
  final _number = TextEditingController();
  final _amount = TextEditingController();
  final _reason = TextEditingController();
  final List<Bill> _bills = [];
  final List<String> _modes = ['Cash', 'UPI', 'Card', 'Bank Transfer', 'Credit', 'Others'];
  String _mode = 'Cash';
  DateTime _time = DateTime.now();
  bool _loading = true;
  int _selectedIndex = 0;

  @override
  void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString('bills') ?? '[]';
    final list = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
    if (!mounted) return;
    setState(() { _bills.addAll(list.map(Bill.fromJson)); _loading = false; });
  }
  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    await p.setString('bills', jsonEncode(_bills.map((b) => b.toJson()).toList()));
  }
  String get _today => '${DateTime.now().year}-${DateTime.now().month.toString().padLeft(2, '0')}-${DateTime.now().day.toString().padLeft(2, '0')}';
  bool _isToday(Bill b) => b.time.startsWith(_today);
  String _stamp(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')} ${TimeOfDay.fromDateTime(d).format(context)}';
  double get _sales => _bills.where((b) => _isToday(b) && b.status == 'Settled').fold(0, (s,b) => s+b.amount);
  double get _pending => _bills.where((b) => _isToday(b) && b.status == 'Pending').fold(0, (s,b) => s+b.amount);
  double get _cancelled => _bills.where((b) => _isToday(b) && b.status == 'Cancelled').fold(0, (s,b) => s+b.amount);

  Future<void> _addBill() async {
    final n = _number.text.trim(); final a = double.tryParse(_amount.text.trim());
    if (n.isEmpty || a == null || a <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter a bill number and valid amount.'))); return;
    }
    if (_bills.any((b) => b.number == n && _isToday(b))) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('This bill number already exists today.'))); return;
    }
    setState(() { _bills.insert(0, Bill(number:n, amount:a, mode:_mode, time:_stamp(_time))); _number.clear(); _amount.clear(); });
    await _save();
  }
  Future<void> _cancel(Bill bill) async {
    _reason.clear();
    final ok = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: Text('Cancel bill ${bill.number}?'),
      content: TextField(controller:_reason, decoration: const InputDecoration(labelText:'Cancellation reason', hintText:'Optional')),
      actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false), child:const Text('Back')),
        FilledButton(onPressed:()=>Navigator.pop(ctx,true), child:const Text('Cancel bill'))]));
    if (ok == true) { setState(() { bill.status='Cancelled'; bill.cancelReason=_reason.text.trim(); }); await _save(); }
  }
  Future<void> _settle(Bill bill) async {
    setState(() => bill.status='Settled'); await _save();
  }
  Future<void> _pickTime() async {
    final t = await showTimePicker(context:context, initialTime:TimeOfDay.fromDateTime(_time));
    if (t != null) setState(() => _time=DateTime(_time.year,_time.month,_time.day,t.hour,t.minute));
  }
  @override
  void dispose() { _number.dispose(); _amount.dispose(); _reason.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final todays = _bills.where(_isToday).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('ThaalBook'), actions:[IconButton(tooltip:'Daily closing', icon:const Icon(Icons.summarize_outlined), onPressed:_closing)]),
      body: _loading ? const Center(child:CircularProgressIndicator()) : Row(children: [
        NavigationRail(selectedIndex: _selectedIndex, onDestinationSelected: (i) => setState(() => _selectedIndex = i), labelType: NavigationRailLabelType.all, backgroundColor: const Color(0xFF17231F), destinations: const [
          NavigationRailDestination(icon: Icon(Icons.receipt_long_outlined), selectedIcon: Icon(Icons.receipt_long), label: Text('Daybook')),
          NavigationRailDestination(icon: Icon(Icons.calculate_outlined), selectedIcon: Icon(Icons.calculate), label: Text('Closing Sheet')),
        ]), const VerticalDivider(width: 1),
        Expanded(child: _selectedIndex == 0 ? Center(
        child: ConstrainedBox(constraints:const BoxConstraints(maxWidth:900), child: ListView(padding:const EdgeInsets.all(20), children:[
          Text('Restaurant Daybook', style:Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height:16),
          Card(child:Padding(padding:const EdgeInsets.all(16), child:Column(crossAxisAlignment:CrossAxisAlignment.stretch, children:[
            Text('Add bill', style:Theme.of(context).textTheme.titleLarge),
            const SizedBox(height:12),
            Wrap(spacing:12, runSpacing:12, children:[
              SizedBox(width:180, child:TextField(controller:_number, decoration:const InputDecoration(labelText:'Bill number', border:OutlineInputBorder()))),
              SizedBox(width:180, child:TextField(controller:_amount, keyboardType:const TextInputType.numberWithOptions(decimal:true), decoration:const InputDecoration(labelText:'Amount (₹)', border:OutlineInputBorder()))),
              SizedBox(width:190, child:DropdownButtonFormField<String>(initialValue:_mode, isExpanded:true, decoration:const InputDecoration(labelText:'Payment mode', border:OutlineInputBorder()), items:_modes.map((m)=>DropdownMenuItem(value:m,child:Text(m))).toList(), onChanged:(v)=>setState(()=>_mode=v!))),
              OutlinedButton.icon(onPressed:_pickTime, icon:const Icon(Icons.schedule), label:Text(TimeOfDay.fromDateTime(_time).format(context))),
            ]),
            const SizedBox(height:12), Align(alignment:Alignment.centerRight, child:FilledButton.icon(onPressed:_addBill, icon:const Icon(Icons.add), label:const Text('Add bill'))),
          ]))),
          const SizedBox(height:12),
          Wrap(spacing:12, runSpacing:12, children:[
            _metric('Settled sales',_sales,Colors.green), _metric('Pending',_pending,Colors.orange), _metric('Cancelled',_cancelled,Colors.red),
          ]),
          const SizedBox(height:20),
          Text('Today\'s bills', style:Theme.of(context).textTheme.titleLarge),
          if(todays.isEmpty) const Padding(padding:EdgeInsets.all(24), child:Text('No bills entered today yet.')),
          ...todays.map((b)=>Card(child:ListTile(
            title:Text('Bill ${b.number}  •  ₹${b.amount.toStringAsFixed(2)}'),
            subtitle:Text('${b.time}  •  ${b.mode}${b.cancelReason.isNotEmpty ? '\nReason: ${b.cancelReason}' : ''}'),
            isThreeLine:b.cancelReason.isNotEmpty,
            trailing:Wrap(crossAxisAlignment:WrapCrossAlignment.center, children:[
              Chip(label:Text(b.status), backgroundColor:b.status=='Cancelled'?Colors.red.shade100:b.status=='Settled'?Colors.green.shade100:Colors.orange.shade100),
              if(b.status=='Pending') PopupMenuButton<String>(onSelected:(v){if(v=='settle') _settle(b); if(v=='cancel') _cancel(b);}, itemBuilder:(_)=>const [PopupMenuItem(value:'settle',child:Text('Mark settled')),PopupMenuItem(value:'cancel',child:Text('Cancel bill'))]),
            ]),
          ))),
          const SizedBox(height:24),
          FilledButton.tonalIcon(onPressed:_closing, icon:const Icon(Icons.summarize), label:const Text('View daily closing')),
        ]))) : const ClosingSheetPage()),
      ]),
    );
  }

  Widget _metric(String label,double value,Color color) => SizedBox(width:220, child:Card(child:Padding(padding:const EdgeInsets.all(16), child:Column(crossAxisAlignment:CrossAxisAlignment.start, children:[
    Text(label, style:TextStyle(color:color,fontWeight:FontWeight.w600)), const SizedBox(height:6), Text('₹${value.toStringAsFixed(2)}', style:Theme.of(context).textTheme.titleLarge),
  ]))));
  void _closing() {
    final settled = _bills
        .where((b) => _isToday(b) && b.status == 'Settled')
        .toList();

    Widget amountTile(String label, double value, Color color, IconData icon) {
      return Expanded(
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: color.withValues(alpha: 0.16)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color, size: 19),
              const SizedBox(height: 10),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  '₹${value.toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: Color(0xFF18332D),
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: const Color(0xFF1B2925),
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520, maxHeight: 720),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(26, 24, 26, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: const Color(0xFF203C32),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: const Icon(
                        Icons.summarize_rounded,
                        color: Color(0xFF137A63),
                        size: 25,
                      ),
                    ),
                    const SizedBox(width: 13),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Daily closing',
                            style: TextStyle(
                              color: Color(0xFF18332D),
                              fontSize: 21,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            _today,
                            style: const TextStyle(
                              color: Color(0xFF71817B),
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Close',
                      onPressed: () => Navigator.pop(ctx),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF137A63),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.check_circle_outline,
                              color: Colors.white70, size: 18),
                          SizedBox(width: 8),
                          Text(
                            'TOTAL SETTLED SALES',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              letterSpacing: 1.0,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 9),
                      Text(
                        '₹${_sales.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 30,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${settled.length} settled bill${settled.length == 1 ? '' : 's'}',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    amountTile('Pending', _pending, const Color(0xFFB7791F),
                        Icons.hourglass_bottom_rounded),
                    const SizedBox(width: 12),
                    amountTile('Cancelled', _cancelled, const Color(0xFFC2414B),
                        Icons.cancel_outlined),
                  ],
                ),
                const SizedBox(height: 24),
                const Text(
                  'PAYMENT BREAKDOWN',
                  style: TextStyle(
                    color: Color(0xFF71817B),
                    fontSize: 11,
                    letterSpacing: 1.1,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 9),
                ..._modes.map((mode) {
                  final total = settled
                      .where((b) => b.mode == mode)
                      .fold(0.0, (sum, bill) => sum + bill.amount);
                  final icon = switch (mode) {
                    'Cash' => Icons.payments_outlined,
                    'UPI' => Icons.qr_code_2_rounded,
                    'Card' => Icons.credit_card_rounded,
                    'Bank Transfer' => Icons.account_balance_outlined,
                    'Credit' => Icons.receipt_long_outlined,
                    _ => Icons.more_horiz_rounded,
                  };
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: const Color(0xFF263832),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(icon,
                              size: 18, color: const Color(0xFF9AB7AA)),
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Text(
                            mode,
                            style: const TextStyle(
                              color: Color(0xFFD0DDD7),
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        Text(
                          '₹${total.toStringAsFixed(2)}',
                          style: const TextStyle(
                            color: Color(0xFF18332D),
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                const Divider(height: 24, color: Color(0xFFE8EEEB)),
                Row(
                  children: [
                    const Icon(Icons.receipt_long_outlined,
                        size: 18, color: Color(0xFF71817B)),
                    const SizedBox(width: 9),
                    const Expanded(
                      child: Text(
                        'Settled bills',
                        style: TextStyle(
                          color: Color(0xFFB8C8C1),
                          fontSize: 14,
                        ),
                      ),
                    ),
                    Text(
                      '${settled.length}',
                      style: const TextStyle(
                        color: Color(0xFF18332D),
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF137A63),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 25, vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Done'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ClosingSheetPage extends StatefulWidget {
  const ClosingSheetPage({super.key});
  @override
  State<ClosingSheetPage> createState() => _ClosingSheetPageState();
}
class _ClosingSheetPageState extends State<ClosingSheetPage> {
  DateTime _date = DateTime.now();
  final _branch=TextEditingController(text: 'HMT KLAMASSERY'),_gross=TextEditingController(),_adjustment=TextEditingController(),
    _zomato=TextEditingController(),_swiggy=TextEditingController(),_toing=TextEditingController(),
    _phonePe=TextEditingController(),_card=TextEditingController(),_expenses=TextEditingController(),
    _opening=TextEditingController(),_actual=TextEditingController();
  late final List<TextEditingController> _fields=[_branch,_gross,_adjustment,_zomato,_swiggy,_toing,_phonePe,_card,_expenses,_opening,_actual];
  bool _loading=true;
  String get _dateKey=>_date.year.toString()+'-'+_date.month.toString().padLeft(2,'0')+'-'+_date.day.toString().padLeft(2,'0');
  double v(TextEditingController c)=>double.tryParse(c.text.trim())??0;
  double get _net=>v(_gross)-v(_adjustment);
  double get _digital=>v(_zomato)+v(_swiggy)+v(_toing)+v(_phonePe)+v(_card);
  double get _cashSales=>_net-_digital;
  double get _expected=>v(_opening)+_cashSales-v(_expenses);
  double get _difference=>v(_actual)-_expected;
  String money(double n)=>'₹'+n.toStringAsFixed(2);
  @override void initState(){super.initState();for(final c in _fields){c.addListener(_changed);}_load();}
  Future<void> _load() async {
    final p=await SharedPreferences.getInstance();final raw=p.getString('closing_sheet_'+_dateKey);
    for(final c in _fields){c.clear();}
    if(raw==null){_branch.text='HMT KLAMASSERY';_opening.text='2000';}
    if(raw!=null){final d=jsonDecode(raw) as Map<String,dynamic>;
      _branch.text=(d['branch']??'').toString().isEmpty?'HMT KLAMASSERY':d['branch'];_gross.text=d['gross']??'';_adjustment.text=d['adjustment']??'';
      _zomato.text=d['zomato']??'';_swiggy.text=d['swiggy']??'';_toing.text=d['toing']??'';
      _phonePe.text=d['phonePe']??'';_card.text=d['card']??'';_expenses.text=d['expenses']??'';
      _opening.text=(d['opening']??'').toString().isEmpty?'2000':d['opening'].toString();_actual.text=d['actual']??'';}
    if(mounted)setState(()=>_loading=false);
  }
  Future<void> _save() async {
    final p=await SharedPreferences.getInstance();
    await p.setString('closing_sheet_'+_dateKey,jsonEncode({'branch':_branch.text,'gross':_gross.text,'adjustment':_adjustment.text,
      'zomato':_zomato.text,'swiggy':_swiggy.text,'toing':_toing.text,'phonePe':_phonePe.text,'card':_card.text,
      'expenses':_expenses.text,'opening':_opening.text,'actual':_actual.text}));
  }
  void _changed(){if(_loading)return;if(mounted)setState((){});_save();}
  Future<void> _pickDate() async {
    final d=await showDatePicker(context:context,initialDate:_date,firstDate:DateTime(2020),lastDate:DateTime(2100));
    if(d==null)return;await _save();setState(()=>_loading=true);_date=d;await _load();
  }
  Widget _input(String label,TextEditingController c,{bool text=false})=>SizedBox(width:245,child:TextField(
    controller:c,keyboardType:text?TextInputType.text:const TextInputType.numberWithOptions(decimal:true),
    decoration:InputDecoration(labelText:label+' *',border:const OutlineInputBorder(),filled:true,fillColor:const Color(0xFF202F2A),prefixText:text?null:'₹ ')));
  Widget _result(String label,double amount,{bool highlight=false})=>Container(width:245,padding:const EdgeInsets.all(15),
    decoration:BoxDecoration(color:highlight?const Color(0xFF203C32):const Color(0xFF1B2925),borderRadius:BorderRadius.circular(12),border:Border.all(color:const Color(0xFF344740))),
    child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(label,style:const TextStyle(color:Color(0xFFB8C8C1),fontSize:13)),const SizedBox(height:6),
      Text(money(amount),style:TextStyle(fontSize:highlight?20:17,fontWeight:FontWeight.w700,color:const Color(0xFFE7F0EC)))]));
  Widget _section(String title,List<Widget> children)=>Card(child:Padding(padding:const EdgeInsets.all(18),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Text(title,style:const TextStyle(fontSize:17,fontWeight:FontWeight.w700,color:Color(0xFFE7F0EC))),const SizedBox(height:14),Wrap(spacing:14,runSpacing:14,children:children)])));
  Future<void> _pdf() async {
    await _save();final doc=pw.Document();
    final rows=<List<String>>[
      ['SALES SUMMARY','AMOUNT'],['Gross Sales',money(v(_gross))],['Adjusted Bill',money(v(_adjustment))],['Net Sales',money(_net)],['',''],
      ['COLLECTIONS','AMOUNT'],['Zomato',money(v(_zomato))],['Swiggy',money(v(_swiggy))],['Toing',money(v(_toing))],
      ['PhonePe',money(v(_phonePe))],['Card',money(v(_card))],['Total Digital Collection',money(_digital)],['',''],
      ['CASH RECONCILIATION','AMOUNT'],['Cash Sales',money(_cashSales)],['Cash Expenses',money(v(_expenses))],
      ['Opening Balance',money(v(_opening))],['Expected Cash in Hand',money(_expected)],['Actual Cash in Hand',money(v(_actual))],['Cash Excess / (Short)',money(_difference)]];
    doc.addPage(pw.Page(pageFormat:PdfPageFormat.a4,margin:const pw.EdgeInsets.all(32),build:(ctx)=>pw.Column(crossAxisAlignment:pw.CrossAxisAlignment.stretch,children:[
      pw.Text('DAILY SALES & CASH CLOSING',style:pw.TextStyle(fontSize:19,fontWeight:pw.FontWeight.bold)),
      pw.SizedBox(height:8),pw.Text('Date: '+_dateKey+'     Outlet / Branch: '+_branch.text),pw.SizedBox(height:22),
      pw.TableHelper.fromTextArray(data:rows,headerDecoration:const pw.BoxDecoration(color:PdfColor(0.90,0.95,0.92)),
        headerStyle:pw.TextStyle(fontWeight:pw.FontWeight.bold,fontSize:10),cellStyle:const pw.TextStyle(fontSize:10),
        cellPadding:const pw.EdgeInsets.symmetric(horizontal:9,vertical:7),border:pw.TableBorder.all(color:PdfColor(0.83,0.87,0.85),width:0.5)),
      pw.SizedBox(height:18),pw.Text('Cash closing: '+(_difference.abs()<0.005?'BALANCED':_difference>0?'CASH EXCESS':'CASH SHORT'),
        style:pw.TextStyle(fontWeight:pw.FontWeight.bold,fontSize:12))])));
    final loc=await getSaveLocation(suggestedName:'ThaalBook_Closing_'+_dateKey+'.pdf');
    if(loc==null||loc.path==null)return;
    await File(loc.path!).writeAsBytes(await doc.save());
    if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('PDF saved: '+loc.path!+'. You can now share this file.')));
  }
  @override void dispose(){for(final c in _fields){c.removeListener(_changed);c.dispose();}super.dispose();}
  @override Widget build(BuildContext context){
    if(_loading)return const Center(child:CircularProgressIndicator());
    final status=_difference.abs()<0.005?'BALANCED':_difference>0?'CASH EXCESS':'CASH SHORT';
    return ListView(padding:const EdgeInsets.all(22),children:[
      Row(children:[const Expanded(child:Text('Daily Sales & Cash Closing',style:TextStyle(fontSize:24,fontWeight:FontWeight.w700,color:Color(0xFFE7F0EC)))),
        OutlinedButton.icon(onPressed:_pickDate,icon:const Icon(Icons.calendar_month),label:Text(_dateKey)),const SizedBox(width:10),
        FilledButton.icon(onPressed:_pdf,icon:const Icon(Icons.picture_as_pdf),label:const Text('Save / Share PDF'))]),
      const Padding(padding:EdgeInsets.only(top:5,bottom:16),child:Text('* Manual entry required    •    Calculated fields update automatically')),
      _section('OUTLET DETAILS',[_input('Outlet / Branch',_branch,text:true)]),
      _section('SALES SUMMARY',[_input('Gross Sales',_gross),_input('Adjusted Bill',_adjustment),_result('Net Sales',_net,highlight:true)]),
      _section('COLLECTIONS',[_input('Zomato',_zomato),_input('Swiggy',_swiggy),_input('Toing',_toing),_input('PhonePe',_phonePe),_input('Card',_card),_result('Total Digital Collection',_digital,highlight:true)]),
      _section('CASH RECONCILIATION',[_result('Net Sales',_net),_result('Cash Sales',_cashSales,highlight:true),_input('Cash Expenses',_expenses),_input('Opening Balance',_opening),_result('Expected Cash in Hand',_expected,highlight:true),_input('Actual Cash in Hand',_actual),_result('Cash Excess / (Short)',_difference)]),
      Card(child:Padding(padding:const EdgeInsets.all(18),child:Row(children:[const Expanded(child:Text('CASH CLOSING STATUS',style:TextStyle(fontWeight:FontWeight.w700))),
        Text(status,style:TextStyle(color:status=='BALANCED'?Colors.green:Colors.deepOrange,fontWeight:FontWeight.w800,fontSize:16))]))),
    ]);
  }
}
