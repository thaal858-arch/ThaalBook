import 'dart:convert';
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
    theme: ThemeData(colorSchemeSeed: const Color(0xFF176B55), useMaterial3: true),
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
      body: _loading ? const Center(child:CircularProgressIndicator()) : Center(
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
        ]))),
    );
  }

  Widget _metric(String label,double value,Color color) => SizedBox(width:220, child:Card(child:Padding(padding:const EdgeInsets.all(16), child:Column(crossAxisAlignment:CrossAxisAlignment.start, children:[
    Text(label, style:TextStyle(color:color,fontWeight:FontWeight.w600)), const SizedBox(height:6), Text('₹${value.toStringAsFixed(2)}', style:Theme.of(context).textTheme.titleLarge),
  ]))));
  void _closing() {
    final settled = _bills.where((b)=>_isToday(b)&&b.status=='Settled').toList();
    showDialog(context:context,builder:(ctx)=>AlertDialog(title:const Text('Daily closing'), content:SizedBox(width:360, child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text('Settled sales: ₹${_sales.toStringAsFixed(2)}'),
      Text('Pending amount: ₹${_pending.toStringAsFixed(2)}'),
      Text('Cancelled amount (excluded): ₹${_cancelled.toStringAsFixed(2)}'),
      const Divider(), ..._modes.map((m){final total=settled.where((b)=>b.mode==m).fold(0.0,(s,b)=>s+b.amount); return Text('$m: ₹${total.toStringAsFixed(2)}');}),
      const SizedBox(height:8), Text('Settled bills: ${settled.length}'),
    ])), actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Close'))]));
  }
}
