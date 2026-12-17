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
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF137A63),
        brightness: Brightness.light,
      ),
      useMaterial3: true,
      scaffoldBackgroundColor: const Color(0xFFF4F7F6),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFFF4F7F6),
        foregroundColor: Color(0xFF18332D),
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
        backgroundColor: Colors.white,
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
                        color: const Color(0xFFE8F4EF),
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
                            color: const Color(0xFFF1F5F3),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(icon,
                              size: 18, color: const Color(0xFF55736A)),
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Text(
                            mode,
                            style: const TextStyle(
                              color: Color(0xFF344A43),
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
                          color: Color(0xFF52665E),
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
