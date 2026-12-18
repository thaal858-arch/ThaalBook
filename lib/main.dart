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
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: const ColorScheme(
        brightness: Brightness.dark,
        primary: Color(0xFF83DCC4),
        onPrimary: Color(0xFF06251D),
        secondary: Color(0xFFB4CFC5),
        onSecondary: Color(0xFF14241F),
        error: Color(0xFFFF7777),
        onError: Color(0xFF310909),
        surface: Color(0xFF182520),
        onSurface: Color(0xFFE7F2ED),
        surfaceContainerLowest: Color(0xFF101A17),
        surfaceContainerLow: Color(0xFF1B2A24),
        surfaceContainer: Color(0xFF20332B),
        surfaceContainerHigh: Color(0xFF293D34),
        surfaceContainerHighest: Color(0xFF344A40),
        outline: Color(0xFF60776C),
        outlineVariant: Color(0xFF3A5147),
        shadow: Colors.black,
        scrim: Colors.black,
        inverseSurface: Color(0xFFE7F2ED),
        onInverseSurface: Color(0xFF182520),
        inversePrimary: Color(0xFF176B56),
        tertiary: Color(0xFFE0B66C),
        onTertiary: Color(0xFF30200A),
      ),
      scaffoldBackgroundColor: const Color(0xFF101A17),
      canvasColor: const Color(0xFF101A17),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF14221D),
        foregroundColor: Color(0xFFE7F2ED),
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: const Color(0xF21D2B25),
        surfaceTintColor: Colors.transparent,
        elevation: 24,
        shadowColor: Colors.black54,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: Color(0x557FD9BD), width: 1),
        ),
        titleTextStyle: const TextStyle(color: Color(0xFFEAF5EF), fontSize: 21, fontWeight: FontWeight.w600),
        contentTextStyle: const TextStyle(color: Color(0xFFD0DED7), fontSize: 14),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF111D18).withValues(alpha: 0.72),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        labelStyle: const TextStyle(color: Color(0xFFB5C9BF)),
        hintStyle: const TextStyle(color: Color(0xFF80958A)),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFF526B5F))),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFF526B5F))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFF83DCC4), width: 1.6)),
      ),
      cardTheme: CardThemeData(
        color: const Color(0xCC1B2A24),
        surfaceTintColor: Colors.transparent,
        elevation: 5,
        shadowColor: Colors.black26,
        margin: const EdgeInsets.symmetric(vertical: 5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: const BorderSide(color: Color(0x223F8069))),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF83DCC4), foregroundColor: const Color(0xFF08271F),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)), padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14))),
      filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(
        backgroundColor: const Color(0xFF83DCC4), foregroundColor: const Color(0xFF08271F),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)), padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13))),
      textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(
        foregroundColor: const Color(0xFF9CE4CF), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)))),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: const Color(0xFF294238), contentTextStyle: const TextStyle(color: Color(0xFFEAF5EF)),
        behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
      dividerTheme: const DividerThemeData(color: Color(0x443F8069), thickness: 1),
    ),
    home: const DaybookPage(),
  );
}

class Bill {
  Bill({required this.number, required this.amount, required this.mode, required this.time,
    this.status = 'Pending', this.cancelReason = '', this.orderType = 'On Store', this.payments = const {}});
  final String number;
  final double amount;
  final String mode;
  final String time;
  String status;
  String cancelReason;
  String orderType;
  Map<String, double> payments;
  Map<String, dynamic> toJson() => {'number': number, 'amount': amount, 'mode': mode, 'payments': payments,
    'time': time, 'status': status, 'cancelReason': cancelReason, 'orderType': orderType};
  factory Bill.fromJson(Map<String, dynamic> j) => Bill(
    number: j['number'], amount: (j['amount'] as num).toDouble(), mode: j['mode'],
    time: j['time'], status: j['status'] ?? 'Pending', cancelReason: j['cancelReason'] ?? '', orderType: j['orderType'] ?? 'On Store', payments: (j['payments'] as Map?)?.map((k,v) => MapEntry(k.toString(), (v as num).toDouble())) ?? {});
}

class DaybookPage extends StatefulWidget {
  const DaybookPage({super.key});
  @override
  State<DaybookPage> createState() => _DaybookPageState();
}

class _DaybookPageState extends State<DaybookPage> {
  final List<Bill> _bills = [];
  final List<String> _modes = ['Cash', 'UPI', 'Card', 'Swiggy', 'Zomato', 'Bank Transfer', 'Credit', 'Others'];
  String _mode = 'Cash';
  String _orderType = 'On Store';
  Map<String, dynamic>? _shopDay;
  bool _loading = true;
  int _selectedIndex = 0;
  DateTime _reportDate = DateTime.now();
  TimeOfDay _reportFrom = const TimeOfDay(hour: 0, minute: 0);
  TimeOfDay _reportTo = const TimeOfDay(hour: 23, minute: 59);

  @override
  void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    final dayRaw = p.getString('active_shop_day');
    if (dayRaw != null) _shopDay = Map<String, dynamic>.from(jsonDecode(dayRaw) as Map);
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
  double get _sales => _bills.where(_isToday).fold(0, (s,b) => s+b.amount);
  int get _todayBillCount => _bills.where(_isToday).length;
  double _modeTotal(String mode) => _bills.where(_isToday).fold(0, (sum,b) => sum + (b.payments.isEmpty ? (b.mode.toLowerCase() == mode.toLowerCase() ? b.amount : 0) : (b.payments[mode] ?? 0)));

  Future<void> _saveShopDay() async {
    final p = await SharedPreferences.getInstance();
    if (_shopDay == null) { await p.remove('active_shop_day'); }
    else { await p.setString('active_shop_day', jsonEncode(_shopDay)); }
  }
  Future<void> _beginShopDay() async {
    final startController = TextEditingController(text: (_shopDay?['nextNumber'] ?? _shopDay?['startNumber'] ?? '').toString());
    DateTime start = DateTime.now();
    final date = await showDatePicker(context: context, initialDate: start, firstDate: DateTime(2020), lastDate: DateTime(2100));
    if (date == null || !mounted) { startController.dispose(); return; }
    final time = await showTimePicker(context: context, initialTime: TimeOfDay.now());
    if (time == null || !mounted) { startController.dispose(); return; }
    final accepted = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Day Begin'),
      content: SizedBox(width: 360, child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text('Start: ${date.day}/${date.month}/${date.year} • ${time.format(context)}'),
        const SizedBox(height: 12),
        TextField(controller: startController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Starting bill number', border: OutlineInputBorder())),
        const SizedBox(height: 8),
        const Text('500 consecutive bill numbers will be available.'),
      ])),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Begin day'))],
    ));
    final first = int.tryParse(startController.text.trim());
    startController.dispose();
    if (accepted != true || first == null || first < 0 || !mounted) return;
    setState(() { _shopDay = {'startAt': DateTime(date.year,date.month,date.day,time.hour,time.minute).toIso8601String(),
      'startNumber': first, 'nextNumber': first, 'endAt': null}; });
    await _saveShopDay();
  }
  Future<void> _endShopDay() async {
    if (_shopDay == null) return;
    final date = DateTime.now();
    final pickedDate = await showDatePicker(context: context, initialDate: date, firstDate: DateTime(2020), lastDate: DateTime(2100));
    if (pickedDate == null || !mounted) return;
    final pickedTime = await showTimePicker(context: context, initialTime: TimeOfDay.now());
    if (pickedTime == null || !mounted) return;
    final ended = DateTime(pickedDate.year,pickedDate.month,pickedDate.day,pickedTime.hour,pickedTime.minute);
    setState(() => _shopDay!['endAt'] = ended.toIso8601String());
    await _saveShopDay();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Day ended. Next suggested bill number: ${_shopDay!['nextNumber']}')));
  }
  Future<void> _openGeneratedBill(int number) async {
    if (_shopDay == null || _shopDay!['endAt'] != null) return;
    final existing = _bills.where((b) => b.number == number.toString()).toList();
    if (existing.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('This bill number is already saved.')));
      return;
    }
    final amountController = TextEditingController();
    final paymentControllers = <String, TextEditingController>{};
    String order = _orderType;
    bool splitPayment = false;
    String mode = _mode;
    final saved = await showDialog<bool>(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, refresh) => AlertDialog(
      title: Text('Bill $number'),
      content: SizedBox(width: 420, child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        DropdownButtonFormField<String>(
          initialValue: order,
          decoration: const InputDecoration(labelText: 'Order type', border: OutlineInputBorder()),
          items: const ['On Store','Swiggy','Zomato','Toing'].map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
          onChanged: (v) => refresh(() { order = v ?? order; splitPayment = false; })),
        const SizedBox(height: 12),
        TextField(controller: amountController, autofocus: true, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Bill amount (₹)', border: OutlineInputBorder())),
        const SizedBox(height: 12),
        if (order == 'On Store') ...[
          DropdownButtonFormField<String>(
            initialValue: mode,
            decoration: const InputDecoration(labelText: 'Payment method', border: OutlineInputBorder()),
            items: const ['Cash','UPI','Card','Bank Transfer','Credit','Others'].map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
            onChanged: (v) => refresh(() => mode = v ?? mode)),
          const SizedBox(height: 8),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Split payment (e.g. Cash + UPI)'),
            value: splitPayment,
            onChanged: (v) => refresh(() => splitPayment = v)),
          if (splitPayment) ...[
            for (final method in const ['Cash','UPI','Card','Bank Transfer','Credit','Others'])
              Padding(padding: const EdgeInsets.only(bottom: 8), child: TextField(
                controller: paymentControllers.putIfAbsent(method, () => TextEditingController()),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(labelText: '$method amount (₹)', border: const OutlineInputBorder()))),
          ],
        ] else Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: Theme.of(context).colorScheme.surfaceContainerHighest, borderRadius: BorderRadius.circular(10)),
          child: const Row(children: [Icon(Icons.lock_outline), SizedBox(width: 8), Expanded(child: Text('Online Paid • Payment method is managed by the platform.'))])),
      ]))),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Save bill'))],
    )));
    final amount = double.tryParse(amountController.text.trim());
    final paymentBreakdown = <String,double>{};
    if (order != 'On Store') {
      paymentBreakdown[order] = amount ?? 0;
      mode = 'Online Paid';
    } else if (splitPayment) {
      for (final entry in paymentControllers.entries) {
        final value = double.tryParse(entry.value.text.trim()) ?? 0;
        if (value > 0) paymentBreakdown[entry.key] = value;
      }
    } else if (amount != null) {
      paymentBreakdown[mode] = amount;
    }
    for (final c in paymentControllers.values) { c.dispose(); }
    amountController.dispose();
    final allocated = paymentBreakdown.values.fold<double>(0, (a,b) => a+b);
    if (saved != true || amount == null || amount <= 0 || !mounted) return;
    if (order == 'On Store' && splitPayment && (paymentBreakdown.isEmpty || (allocated - amount).abs() > 0.009)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Payment amounts must add up to the bill amount.')));
      return;
    }
    if (order == 'On Store' && splitPayment) mode = paymentBreakdown.keys.join(' + ');
    final startAt = DateTime.parse(_shopDay!['startAt'] as String);
    setState(() {
      _bills.insert(0, Bill(number: number.toString(), amount: amount, mode: mode,
        time: _stamp(startAt), orderType: order, payments: paymentBreakdown));
      _mode = mode; _orderType = order;
      _shopDay!['nextNumber'] = number + 1;
    });
    await _save();
    await _saveShopDay();
  }
  String _billPaymentLabel(Bill bill) {
    if (bill.orderType != 'On Store') return bill.orderType;
    if (bill.payments.isEmpty) return bill.mode;
    return bill.payments.entries.map((e) => '${e.key}: ₹${e.value.toStringAsFixed(0)}').join(' + ');
  }

  Color _orderTypeColor(String orderType) {
    switch (orderType) {
      case 'On Store': return const Color(0xFF36CFC9);
      case 'Swiggy': return const Color(0xFFFFC247);
      case 'Zomato': return const Color(0xFFFF5B5B);
      case 'Toing': return const Color(0xFF55C878);
      default: return Theme.of(context).colorScheme.primary;
    }
  }

  Widget _shopDayPanel() {
    final active = _shopDay != null && _shopDay!['endAt'] == null;
    final start = _shopDay == null ? null : DateTime.tryParse(_shopDay!['startAt'] as String);
    final first = (_shopDay?['startNumber'] as num?)?.toInt() ?? 0;
    final last = first + 499;
    final next = (_shopDay?['nextNumber'] as num?)?.toInt() ?? first;
    return Card(child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [Expanded(child: Text('Shop Working Hours', style: Theme.of(context).textTheme.titleLarge)),
        if (!active) FilledButton.icon(onPressed: _beginShopDay, icon: const Icon(Icons.play_arrow), label: const Text('Day Begin'))
        else OutlinedButton.icon(onPressed: _endShopDay, icon: const Icon(Icons.stop), label: const Text('Day End'))]),
      if (_shopDay == null) const Padding(padding: EdgeInsets.only(top: 8), child: Text('Start a shop day to generate bill numbers.'))
      else ...[
        Text('Start: ${start == null ? '' : _stamp(start)} • Series: $first–$last'),
        if (!active) Text('Day ended: ${_shopDay!['endAt']} • Next suggestion: $next'),
        if (active) ...[
          const SizedBox(height: 12),
          LayoutBuilder(builder: (context, constraints) {
            const gap = 8.0;
            final width = (constraints.maxWidth - gap * 5) / 6;
            return GridView.builder(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
              itemCount: 500, gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 8, crossAxisSpacing: gap, mainAxisSpacing: gap, childAspectRatio: 1.15),
              itemBuilder: (context, index) {
                final number = first + index;
                final bill = _bills.where((b) => b.number == number.toString()).firstOrNull;
                final orderColor = bill == null ? const Color(0xFF9AA6A1) : _orderTypeColor(bill.orderType);
                return SizedBox(width: width, child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.all(3),
                    foregroundColor: orderColor,
                    backgroundColor: bill == null ? null : orderColor.withValues(alpha: 0.18),
                    side: BorderSide(color: bill == null ? const Color(0xFF66716C) : orderColor, width: bill == null ? 1 : 1.5),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                  onPressed: bill == null ? () => _openGeneratedBill(number) : null,
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    FittedBox(child: Text('$number', style: const TextStyle(fontWeight: FontWeight.w700))),
                    if (bill != null) ...[
                      FittedBox(child: Text('₹${bill.amount.toStringAsFixed(0)}', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700))),
                      FittedBox(child: Text(_billPaymentLabel(bill), style: const TextStyle(fontSize: 9), maxLines: 1, overflow: TextOverflow.ellipsis)),
                    ],
                  ]),
                ));
              });
          }),
        ],
      ],
    ])));
  }
  @override
  void dispose() { super.dispose(); }

  DateTime? _billDateTime(Bill bill) {
    final direct = DateTime.tryParse(bill.time);
    if (direct != null) return direct;
    final match = RegExp(r'^(\d{4}-\d{2}-\d{2})\s+(\d{1,2}):(\d{2})\s*(AM|PM), caseSensitive: false).firstMatch(bill.time.trim());
    if (match == null) return null;
    var hour = int.parse(match.group(2)!);
    final minute = int.parse(match.group(3)!);
    final period = match.group(4)!.toUpperCase();
    if (period == 'PM' && hour != 12) hour += 12;
    if (period == 'AM' && hour == 12) hour = 0;
    final date = DateTime.tryParse(match.group(1)!);
    return date == null ? null : DateTime(date.year,date.month,date.day,hour,minute);
  }

  String get _reportDateKey => '${_reportDate.year}-${_reportDate.month.toString().padLeft(2,'0')}-${_reportDate.day.toString().padLeft(2,'0')}';
  int _minutes(TimeOfDay t) => t.hour * 60 + t.minute;

  Widget _dashboardPage() {
    return ListView(padding: const EdgeInsets.all(20), children: [
      Text('Dashboard', style: Theme.of(context).textTheme.headlineSmall),
      const SizedBox(height: 20),
      Wrap(spacing: 12, runSpacing: 12, children: [
        _metric('Total Sales',_sales,Colors.green),
        _metric('Cash',_modeTotal('Cash'),Colors.green),
        _metric('UPI',_modeTotal('UPI'),Colors.teal),
        _metric('Card',_modeTotal('Card'),Colors.blue),
        _metric('Swiggy',_modeTotal('Swiggy'),Colors.deepOrange),
        _metric('Zomato',_modeTotal('Zomato'),Colors.red),
        _metric('Toing',_modeTotal('Toing'),Colors.lightGreen),
        _countMetric('Total Bills',_todayBillCount,Colors.amber),
      ]),
    ]);
  }

  Widget _daybookPage() => ListView(padding: const EdgeInsets.all(20), children: [
    Text('Daybook', style: Theme.of(context).textTheme.headlineSmall),
    const SizedBox(height: 16),
    _shopDayPanel(),
  ]);

  Widget _reportsPage() {
    final from = _minutes(_reportFrom);
    final to = _minutes(_reportTo);
    final selected = _bills.where((b) {
      final dt = _billDateTime(b);
      if (dt == null || '${dt.year}-${dt.month.toString().padLeft(2,'0')}-${dt.day.toString().padLeft(2,'0')}' != _reportDateKey) return false;
      final minute = dt.hour * 60 + dt.minute;
      return minute >= from && minute <= to;
    }).toList()..sort((a,b) => (_billDateTime(a) ?? DateTime(1900)).compareTo(_billDateTime(b) ?? DateTime(1900)));
    final total = selected.fold<double>(0,(v,b)=>v+b.amount);
    return ListView(padding: const EdgeInsets.all(20), children: [
      Text('Reports', style: Theme.of(context).textTheme.headlineSmall),
      const SizedBox(height: 16),
      Card(child: Padding(padding: const EdgeInsets.all(16), child: Wrap(spacing: 12, runSpacing: 12, crossAxisAlignment: WrapCrossAlignment.center, children: [
        OutlinedButton.icon(onPressed: () async {
          final d = await showDatePicker(context: context, initialDate: _reportDate, firstDate: DateTime(2020), lastDate: DateTime(2100));
          if (d != null && mounted) setState(() => _reportDate = d);
        }, icon: const Icon(Icons.calendar_month), label: Text(_reportDateKey)),
        OutlinedButton.icon(onPressed: () async {
          final t = await showTimePicker(context: context, initialTime: _reportFrom);
          if (t != null && mounted) setState(() => _reportFrom = t);
        }, icon: const Icon(Icons.schedule), label: Text('From ${_reportFrom.format(context)}')),
        OutlinedButton.icon(onPressed: () async {
          final t = await showTimePicker(context: context, initialTime: _reportTo);
          if (t != null && mounted) setState(() => _reportTo = t);
        }, icon: const Icon(Icons.schedule), label: Text('To ${_reportTo.format(context)}')),
      ]))),
      const SizedBox(height: 12),
      Wrap(spacing: 12, runSpacing: 12, children: [
        _metric('Total Sales',total,Colors.green),
        _countMetric('Total Bills',selected.length,Colors.amber),
      ]),
      const SizedBox(height: 16),
      Text('Bill Details', style: Theme.of(context).textTheme.titleLarge),
      if (selected.isEmpty) const Padding(padding: EdgeInsets.all(24), child: Text('No bills found for this date and time range.')),
      ...selected.map((b) => Card(child: ListTile(
        leading: CircleAvatar(backgroundColor: _orderTypeColor(b.orderType).withValues(alpha: 0.18), child: Icon(Icons.receipt_long, color: _orderTypeColor(b.orderType))),
        title: Text('Bill ${b.number}  •  ₹${b.amount.toStringAsFixed(2)}'),
        subtitle: Text('${_billDateTime(b) == null ? b.time : TimeOfDay.fromDateTime(_billDateTime(b)!).format(context)}  •  ${b.orderType}  •  ${_billPaymentLabel(b)}\\nBill Entry'),
        isThreeLine: true,
      ))),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ThaalBook'), actions:[IconButton(tooltip:'Daily closing', icon:const Icon(Icons.summarize_outlined), onPressed:_closing)]),
      body: _loading ? const Center(child:CircularProgressIndicator()) : Row(children: [
        NavigationRail(selectedIndex: _selectedIndex, onDestinationSelected: (i) => setState(() => _selectedIndex = i), labelType: NavigationRailLabelType.all, backgroundColor: const Color(0xFF17231F), destinations: const [
          NavigationRailDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard), label: Text('Dashboard')),
          NavigationRailDestination(icon: Icon(Icons.receipt_long_outlined), selectedIcon: Icon(Icons.receipt_long), label: Text('Daybook')),
          NavigationRailDestination(icon: Icon(Icons.assessment_outlined), selectedIcon: Icon(Icons.assessment), label: Text('Reports')),
          NavigationRailDestination(icon: Icon(Icons.calculate_outlined), selectedIcon: Icon(Icons.calculate), label: Text('Closing Sheet')),
        ]),
        const VerticalDivider(width: 1),
        Expanded(child: switch (_selectedIndex) {
          0 => _dashboardPage(),
          1 => _daybookPage(),
          2 => _reportsPage(),
          _ => const ClosingSheetPage(),
        }),
      ]),
    );
  }

  Widget _metric(String label,double value,Color color) => SizedBox(width:220, child:Card(child:Padding(padding:const EdgeInsets.all(16), child:Column(crossAxisAlignment:CrossAxisAlignment.start, children:[
    Text(label, style:TextStyle(color:color,fontWeight:FontWeight.w600)), const SizedBox(height:6), Text('₹${value.toStringAsFixed(2)}', style:Theme.of(context).textTheme.titleLarge),
  ]))));
  Widget _countMetric(String label,int value,Color color) => SizedBox(width:220, child:Card(child:Padding(padding:const EdgeInsets.all(16), child:Column(crossAxisAlignment:CrossAxisAlignment.start, children:[
    Text(label, style:TextStyle(color:color,fontWeight:FontWeight.w600)), const SizedBox(height:6), Text('$value', style:Theme.of(context).textTheme.titleLarge),
  ]))));
  void _closing() {
    final settled = _bills.where(_isToday).toList();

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
                            'TOTAL SALES',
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
                        '${settled.length} bills entered',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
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
                        'Total bills entered',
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
  late final Map<TextEditingController,FocusNode> _fieldFocus;
  final FocusNode _pdfFocus=FocusNode(debugLabel:'Save PDF');
  void _advanceFocus(TextEditingController current){
    const order=['gross','adjustment','zomato','swiggy','toing','phonePe','card','expenses','opening','actual','branch'];
    final controllers=<String,TextEditingController>{
      'gross':_gross,'adjustment':_adjustment,'zomato':_zomato,'swiggy':_swiggy,
      'toing':_toing,'phonePe':_phonePe,'card':_card,'expenses':_expenses,
      'opening':_opening,'actual':_actual,'branch':_branch,
    };
    final index=order.indexWhere((key)=>identical(controllers[key],current));
    if(index>=0&&index<order.length-1){
      _fieldFocus[controllers[order[index+1]]]?.requestFocus();
    }else{
      _pdfFocus.requestFocus();
    }
  }
  bool _loading=true;
  String get _dateKey=>_date.year.toString()+'-'+_date.month.toString().padLeft(2,'0')+'-'+_date.day.toString().padLeft(2,'0');
  double v(TextEditingController c)=>double.tryParse(c.text.trim())??0;
  double get _net=>v(_gross)-v(_adjustment);
  double get _digital=>v(_zomato)+v(_swiggy)+v(_toing)+v(_phonePe)+v(_card);
  double get _cashSales=>_net-_digital;
  double get _expected=>v(_opening)+_cashSales-v(_expenses);
  double get _difference=>v(_actual)-_expected;
  String money(double n)=>'Rs. '+n.toStringAsFixed(2);
  @override void initState(){
    super.initState();
    _fieldFocus={
      _gross:FocusNode(debugLabel:'Gross Sales'),
      _adjustment:FocusNode(debugLabel:'Adjusted Bill'),
      _zomato:FocusNode(debugLabel:'Zomato'),
      _swiggy:FocusNode(debugLabel:'Swiggy'),
      _toing:FocusNode(debugLabel:'Toing'),
      _phonePe:FocusNode(debugLabel:'PhonePe'),
      _card:FocusNode(debugLabel:'Card'),
      _expenses:FocusNode(debugLabel:'Cash Expenses'),
      _opening:FocusNode(debugLabel:'Opening Balance'),
      _actual:FocusNode(debugLabel:'Actual Cash'),
      _branch:FocusNode(debugLabel:'Outlet / Branch'),
    };
    for(final c in _fields){c.addListener(_changed);}
    _load();
  }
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
  Widget _input(String label,TextEditingController c,{bool text=false})=>SizedBox(
    width:double.infinity,height:58,
    child:TextField(
      controller:c,
      focusNode:_fieldFocus[c],
      autofocus:identical(c,_gross),
      textInputAction:TextInputAction.next,
      onSubmitted:(_)=>_advanceFocus(c),
      keyboardType:text?TextInputType.text:const TextInputType.numberWithOptions(decimal:true),
      decoration:InputDecoration(labelText:label+' *',border:const OutlineInputBorder(),filled:true,
        fillColor:const Color(0xFF202F2A),prefixText:text?null:'₹ ',
        contentPadding:const EdgeInsets.symmetric(horizontal:12,vertical:16))),
  );

  Widget _result(String label,double amount,{bool highlight=false})=>Container(
    width:double.infinity,height:58,padding:const EdgeInsets.symmetric(horizontal:13,vertical:8),
    alignment:Alignment.centerLeft,
    decoration:BoxDecoration(color:highlight?const Color(0xFF203C32):const Color(0xFF1B2925),
      borderRadius:BorderRadius.circular(12),border:Border.all(color:const Color(0xFF344740))),
    child:Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisAlignment:MainAxisAlignment.center,
      children:[Text(label,maxLines:1,overflow:TextOverflow.ellipsis,
        style:const TextStyle(color:Color(0xFFB8C8C1),fontSize:11)),const SizedBox(height:3),
        Text(money(amount),maxLines:1,overflow:TextOverflow.ellipsis,
          style:TextStyle(fontSize:highlight?16:14,fontWeight:FontWeight.w700,color:const Color(0xFFE7F0EC)))]),
  );

  Widget _section(String title,List<Widget> children)=>Card(
    margin:const EdgeInsets.only(bottom:10),
    child:Padding(padding:const EdgeInsets.all(14),
      child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text(title,style:const TextStyle(fontSize:15,fontWeight:FontWeight.w700,color:Color(0xFFE7F0EC))),
        const SizedBox(height:11),
        LayoutBuilder(builder:(context,constraints){
          const spacing=10.0;
          final columns=(constraints.maxWidth/250).floor().clamp(1,4);
          final width=(constraints.maxWidth-spacing*(columns-1))/columns;
          return Wrap(spacing:spacing,runSpacing:10,
            children:children.map((child)=>SizedBox(width:width,child:child)).toList());
        }),
      ])),
  );

  Map<String, dynamic> _snapshot() => {
    'date': _dateKey, 'savedAt': DateTime.now().toIso8601String(),
    'branch': _branch.text.trim(), 'gross': v(_gross), 'adjustment': v(_adjustment),
    'net': _net, 'zomato': v(_zomato), 'swiggy': v(_swiggy), 'toing': v(_toing),
    'phonePe': v(_phonePe), 'card': v(_card), 'digital': _digital, 'cashSales': _cashSales,
    'expenses': v(_expenses), 'opening': v(_opening), 'expected': _expected,
    'actual': v(_actual), 'difference': _difference,
    'status': _difference.abs() < 0.005 ? 'BALANCED' : _difference > 0 ? 'CASH EXCESS' : 'CASH SHORT',
  };

  Future<void> _addToHistory(Map<String, dynamic> entry) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('closing_sheet_history');
    final history = raw == null ? <Map<String, dynamic>>[] :
      (jsonDecode(raw) as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
    history.insert(0, entry);
    await prefs.setString('closing_sheet_history', jsonEncode(history));
  }

  Future<void> _clearAfterSave() async {
    for (final c in _fields) { c.clear(); }
    _branch.text = 'HMT KLAMASSERY';
    _opening.text = '2000';
    await _save();
    if (mounted) setState(() {});
  }

  Widget _historyLine(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(children: [
      Expanded(child: Text(label, style: const TextStyle(color: Color(0xFFB8C8C1)))),
      Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
    ]),
  );

  Future<void> _showHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('closing_sheet_history');
    final history = raw == null ? <Map<String, dynamic>>[] :
      (jsonDecode(raw) as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
    if (!mounted) return;
    await showDialog<void>(context: context, builder: (ctx) => AlertDialog(
      backgroundColor: const Color(0xFF1B2925),
      title: const Text('Closing History'),
      content: SizedBox(width: 620, height: 440,
        child: history.isEmpty ? const Center(child: Text('No saved closing records yet.')) :
        ListView.separated(
          itemCount: history.length,
          separatorBuilder: (_, __) => const Divider(color: Color(0xFF344740)),
          itemBuilder: (context, index) {
            final item = history[index];
            final dt = DateTime.tryParse(item['savedAt']?.toString() ?? '');
            final saved = dt == null ? '' : dt.toLocal().toString().substring(0, 16);
            final net = (item['net'] as num?)?.toDouble() ?? 0;
            final diff = (item['difference'] as num?)?.toDouble() ?? 0;
            return ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text((item['date'] ?? '') .toString() + ' • ' + (item['branch'] ?? '').toString()),
              subtitle: Text('Saved: ' + saved + '\nNet sales: ' + money(net) + ' • Difference: ' + money(diff)),
              isThreeLine: true,
              trailing: Text((item['status'] ?? '').toString()),
              onTap: () => showDialog<void>(context: ctx, builder: (detailCtx) => AlertDialog(
                backgroundColor: const Color(0xFF1B2925),
                title: Text('Closing • ' + (item['date'] ?? '').toString()),
                content: SizedBox(width: 420, child: SingleChildScrollView(child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _historyLine('Outlet', (item['branch'] ?? '').toString()),
                    _historyLine('Gross Sales', money((item['gross'] as num?)?.toDouble() ?? 0)),
                    _historyLine('Adjusted Bill', money((item['adjustment'] as num?)?.toDouble() ?? 0)),
                    _historyLine('Net Sales', money(net)),
                    _historyLine('Digital Collection', money((item['digital'] as num?)?.toDouble() ?? 0)),
                    _historyLine('Cash Sales', money((item['cashSales'] as num?)?.toDouble() ?? 0)),
                    _historyLine('Cash Expenses', money((item['expenses'] as num?)?.toDouble() ?? 0)),
                    _historyLine('Opening Balance', money((item['opening'] as num?)?.toDouble() ?? 0)),
                    _historyLine('Expected Cash', money((item['expected'] as num?)?.toDouble() ?? 0)),
                    _historyLine('Actual Cash', money((item['actual'] as num?)?.toDouble() ?? 0)),
                    _historyLine('Excess / (Short)', money(diff)),
                  ],
                ))),
                actions: [TextButton(onPressed: () => Navigator.pop(detailCtx), child: const Text('Close'))],
              )),
            );
          },
        )),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Done'))],
    ));
  }

  Future<void> _pdf() async {
    final entry = _snapshot();
    final doc = pw.Document();
    const darkGreen = PdfColor(0.07, 0.28, 0.22);
    const lightGreen = PdfColor(0.91, 0.96, 0.93);
    const border = PdfColor(0.82, 0.88, 0.84);
    pw.Widget sectionTitle(String title) => pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: pw.BoxDecoration(color: darkGreen, borderRadius: pw.BorderRadius.circular(4)),
      child: pw.Text(title, style: pw.TextStyle(color: PdfColors.white, fontSize: 10, fontWeight: pw.FontWeight.bold)),
    );
    pw.Widget amountCard(String label, double value) => pw.Expanded(child: pw.Container(
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(color: lightGreen, border: pw.Border.all(color: border), borderRadius: pw.BorderRadius.circular(5)),
      child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
        pw.Text(label, style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700)),
        pw.SizedBox(height: 5),
        pw.Text(money(value), style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold, color: darkGreen)),
      ]),
    ));
    pw.Widget dataTable(List<List<String>> rows) => pw.TableHelper.fromTextArray(
      data: rows,
      headerDecoration: const pw.BoxDecoration(color: lightGreen),
      headerStyle: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold, color: darkGreen),
      cellStyle: const pw.TextStyle(fontSize: 9),
      cellPadding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      border: pw.TableBorder.all(color: border, width: 0.5),
    );
    doc.addPage(pw.Page(pageFormat: PdfPageFormat.a4, margin: const pw.EdgeInsets.all(34),
      build: (ctx) => pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.stretch, children: [
        pw.Container(padding: const pw.EdgeInsets.all(18),
          decoration: pw.BoxDecoration(color: darkGreen, borderRadius: pw.BorderRadius.circular(8)),
          child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
            pw.Text('THAALBOOK', style: pw.TextStyle(color: PdfColors.white, fontSize: 10, letterSpacing: 2, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 7),
            pw.Text('DAILY SALES & CASH CLOSING', style: pw.TextStyle(color: PdfColors.white, fontSize: 19, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 7),
            pw.Text('Outlet: ' + _branch.text.trim() + '     Date: ' + _dateKey, style: const pw.TextStyle(color: PdfColors.white, fontSize: 9)),
          ])),
        pw.SizedBox(height: 16),
        pw.Row(children: [amountCard('GROSS SALES', v(_gross)), pw.SizedBox(width: 8), amountCard('NET SALES', _net), pw.SizedBox(width: 8), amountCard('DIGITAL COLLECTION', _digital)]),
        pw.SizedBox(height: 17), sectionTitle('SALES SUMMARY'), pw.SizedBox(height: 5),
        dataTable([['Description', 'Amount'], ['Gross Sales', money(v(_gross))], ['Adjusted Bill', money(v(_adjustment))], ['Net Sales', money(_net)]]),
        pw.SizedBox(height: 14), sectionTitle('PAYMENT COLLECTIONS'), pw.SizedBox(height: 5),
        dataTable([['Collection Mode', 'Amount'], ['Zomato', money(v(_zomato))], ['Swiggy', money(v(_swiggy))], ['Toing', money(v(_toing))], ['PhonePe', money(v(_phonePe))], ['Card', money(v(_card))], ['TOTAL DIGITAL COLLECTION', money(_digital)]]),
        pw.SizedBox(height: 14), sectionTitle('CASH RECONCILIATION'), pw.SizedBox(height: 5),
        dataTable([['Description', 'Amount'], ['Cash Sales', money(_cashSales)], ['Cash Expenses', money(v(_expenses))], ['Opening Balance', money(v(_opening))], ['Expected Cash in Hand', money(_expected)], ['Actual Cash in Hand', money(v(_actual))], ['Cash Excess / (Short)', money(_difference)]]),
        pw.SizedBox(height: 12),
        pw.Container(padding: const pw.EdgeInsets.all(12), decoration: pw.BoxDecoration(color: lightGreen, border: pw.Border.all(color: border), borderRadius: pw.BorderRadius.circular(5)),
          child: pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
            pw.Text('CASH CLOSING STATUS', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: darkGreen)),
            pw.Text(entry['status'].toString(), style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold, color: darkGreen)),
          ])),
        pw.Spacer(), pw.Divider(color: border),
        pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
          pw.Text('Prepared by: ____________________', style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700)),
          pw.Text('Verified by: ____________________', style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700)),
        ]),
        pw.SizedBox(height: 8), pw.Center(child: pw.Text('Generated by ThaalBook', style: const pw.TextStyle(fontSize: 7, color: PdfColors.grey600))),
      ]),
    ));
    final location = await getSaveLocation(suggestedName: 'ThaalBook_Closing_' + _dateKey + '.pdf');
    if (location == null) return;
    final filePath = location.path;
    await File(filePath).writeAsBytes(await doc.save());
    await _addToHistory(entry);
    await _clearAfterSave();
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Closing saved and PDF created: ' + filePath)));
  }
  @override void dispose(){
    for(final c in _fields){c.removeListener(_changed);c.dispose();}
    for(final node in _fieldFocus.values){node.dispose();}
    _pdfFocus.dispose();
    super.dispose();
  }
  @override Widget build(BuildContext context){
    if(_loading)return const Center(child:CircularProgressIndicator());
    final status=_difference.abs()<0.005?'BALANCED':_difference>0?'CASH EXCESS':'CASH SHORT';
    return ListView(padding:const EdgeInsets.all(14),children:[
      Wrap(alignment:WrapAlignment.spaceBetween,crossAxisAlignment:WrapCrossAlignment.center,
        spacing:8,runSpacing:8,children:[
          const Text('Daily Sales & Cash Closing',style:TextStyle(fontSize:22,fontWeight:FontWeight.w700,color:Color(0xFFE7F0EC))),
          Wrap(spacing:8,runSpacing:8,children:[
            OutlinedButton.icon(onPressed:_pickDate,icon:const Icon(Icons.calendar_month),label:Text(_dateKey)),
            OutlinedButton.icon(onPressed:_showHistory,icon:const Icon(Icons.history),label:const Text('History')),
            FilledButton.icon(focusNode:_pdfFocus,onPressed:_pdf,icon:const Icon(Icons.picture_as_pdf),label:const Text('Save PDF')),
          ]),
        ]),
      const Padding(padding:EdgeInsets.only(top:4,bottom:10),
        child:Text('* Manual entry required  •  Calculated fields update automatically',style:TextStyle(fontSize:12,color:Color(0xFFB8C8C1)))),
      _section('OUTLET DETAILS',[_input('Outlet / Branch',_branch,text:true)]),
      _section('SALES SUMMARY',[_input('Gross Sales',_gross),_input('Adjusted Bill',_adjustment),_result('Net Sales',_net,highlight:true)]),
      _section('COLLECTIONS',[_input('Zomato',_zomato),_input('Swiggy',_swiggy),_input('Toing',_toing),_input('PhonePe',_phonePe),_input('Card',_card),_result('Total Digital Collection',_digital,highlight:true)]),
      _section('CASH RECONCILIATION',[_result('Net Sales',_net),_result('Cash Sales',_cashSales,highlight:true),_input('Cash Expenses',_expenses),_input('Opening Balance',_opening),_result('Expected Cash in Hand',_expected,highlight:true),_input('Actual Cash in Hand',_actual),_result('Cash Excess / (Short)',_difference)]),
      Card(margin:const EdgeInsets.only(bottom:10),
        child:Padding(padding:const EdgeInsets.symmetric(horizontal:16,vertical:13),
          child:Row(children:[
            const Expanded(child:Text('CASH CLOSING STATUS',style:TextStyle(fontWeight:FontWeight.w700))),
            Text(status,style:TextStyle(color:status=='BALANCED'?Colors.green:Colors.deepOrange,fontWeight:FontWeight.w800,fontSize:15)),
          ]))),
    ]);
  }
}
, caseSensitive: false).firstMatch(bill.time.trim());
    if (match == null) return null;
    var hour = int.parse(match.group(2)!);
    final minute = int.parse(match.group(3)!);
    final period = match.group(4)!.toUpperCase();
    if (period == 'PM' && hour != 12) hour += 12;
    if (period == 'AM' && hour == 12) hour = 0;
    final date = DateTime.tryParse(match.group(1)!);
    return date == null ? null : DateTime(date.year,date.month,date.day,hour,minute);
  }

  String get _reportDateKey => '${_reportDate.year}-${_reportDate.month.toString().padLeft(2,'0')}-${_reportDate.day.toString().padLeft(2,'0')}';
  int _minutes(TimeOfDay t) => t.hour * 60 + t.minute;

  Widget _dashboardPage() {
    return ListView(padding: const EdgeInsets.all(20), children: [
      Text('Dashboard', style: Theme.of(context).textTheme.headlineSmall),
      const SizedBox(height: 20),
      Wrap(spacing: 12, runSpacing: 12, children: [
        _metric('Total Sales',_sales,Colors.green),
        _metric('Cash',_modeTotal('Cash'),Colors.green),
        _metric('UPI',_modeTotal('UPI'),Colors.teal),
        _metric('Card',_modeTotal('Card'),Colors.blue),
        _metric('Swiggy',_modeTotal('Swiggy'),Colors.deepOrange),
        _metric('Zomato',_modeTotal('Zomato'),Colors.red),
        _metric('Toing',_modeTotal('Toing'),Colors.lightGreen),
        _countMetric('Total Bills',_todayBillCount,Colors.amber),
      ]),
    ]);
  }

  Widget _daybookPage() => ListView(padding: const EdgeInsets.all(20), children: [
    Text('Daybook', style: Theme.of(context).textTheme.headlineSmall),
    const SizedBox(height: 16),
    _shopDayPanel(),
  ]);

  Widget _reportsPage() {
    final from = _minutes(_reportFrom);
    final to = _minutes(_reportTo);
    final selected = _bills.where((b) {
      final dt = _billDateTime(b);
      if (dt == null || '${dt.year}-${dt.month.toString().padLeft(2,'0')}-${dt.day.toString().padLeft(2,'0')}' != _reportDateKey) return false;
      final minute = dt.hour * 60 + dt.minute;
      return minute >= from && minute <= to;
    }).toList()..sort((a,b) => (_billDateTime(a) ?? DateTime(1900)).compareTo(_billDateTime(b) ?? DateTime(1900)));
    final total = selected.fold<double>(0,(v,b)=>v+b.amount);
    return ListView(padding: const EdgeInsets.all(20), children: [
      Text('Reports', style: Theme.of(context).textTheme.headlineSmall),
      const SizedBox(height: 16),
      Card(child: Padding(padding: const EdgeInsets.all(16), child: Wrap(spacing: 12, runSpacing: 12, crossAxisAlignment: WrapCrossAlignment.center, children: [
        OutlinedButton.icon(onPressed: () async {
          final d = await showDatePicker(context: context, initialDate: _reportDate, firstDate: DateTime(2020), lastDate: DateTime(2100));
          if (d != null && mounted) setState(() => _reportDate = d);
        }, icon: const Icon(Icons.calendar_month), label: Text(_reportDateKey)),
        OutlinedButton.icon(onPressed: () async {
          final t = await showTimePicker(context: context, initialTime: _reportFrom);
          if (t != null && mounted) setState(() => _reportFrom = t);
        }, icon: const Icon(Icons.schedule), label: Text('From ${_reportFrom.format(context)}')),
        OutlinedButton.icon(onPressed: () async {
          final t = await showTimePicker(context: context, initialTime: _reportTo);
          if (t != null && mounted) setState(() => _reportTo = t);
        }, icon: const Icon(Icons.schedule), label: Text('To ${_reportTo.format(context)}')),
      ]))),
      const SizedBox(height: 12),
      Wrap(spacing: 12, runSpacing: 12, children: [
        _metric('Total Sales',total,Colors.green),
        _countMetric('Total Bills',selected.length,Colors.amber),
      ]),
      const SizedBox(height: 16),
      Text('Bill Details', style: Theme.of(context).textTheme.titleLarge),
      if (selected.isEmpty) const Padding(padding: EdgeInsets.all(24), child: Text('No bills found for this date and time range.')),
      ...selected.map((b) => Card(child: ListTile(
        leading: CircleAvatar(backgroundColor: _orderTypeColor(b.orderType).withValues(alpha: 0.18), child: Icon(Icons.receipt_long, color: _orderTypeColor(b.orderType))),
        title: Text('Bill ${b.number}  •  ₹${b.amount.toStringAsFixed(2)}'),
        subtitle: Text('${_billDateTime(b) == null ? b.time : TimeOfDay.fromDateTime(_billDateTime(b)!).format(context)}  •  ${b.orderType}  •  ${_billPaymentLabel(b)}\\nBill Entry'),
        isThreeLine: true,
      ))),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ThaalBook'), actions:[IconButton(tooltip:'Daily closing', icon:const Icon(Icons.summarize_outlined), onPressed:_closing)]),
      body: _loading ? const Center(child:CircularProgressIndicator()) : Row(children: [
        NavigationRail(selectedIndex: _selectedIndex, onDestinationSelected: (i) => setState(() => _selectedIndex = i), labelType: NavigationRailLabelType.all, backgroundColor: const Color(0xFF17231F), destinations: const [
          NavigationRailDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard), label: Text('Dashboard')),
          NavigationRailDestination(icon: Icon(Icons.receipt_long_outlined), selectedIcon: Icon(Icons.receipt_long), label: Text('Daybook')),
          NavigationRailDestination(icon: Icon(Icons.assessment_outlined), selectedIcon: Icon(Icons.assessment), label: Text('Reports')),
          NavigationRailDestination(icon: Icon(Icons.calculate_outlined), selectedIcon: Icon(Icons.calculate), label: Text('Closing Sheet')),
        ]),
        const VerticalDivider(width: 1),
        Expanded(child: switch (_selectedIndex) {
          0 => _dashboardPage(),
          1 => _daybookPage(),
          2 => _reportsPage(),
          _ => const ClosingSheetPage(),
        }),
      ]),
    );
  }

  Widget _metric(String label,double value,Color color) => SizedBox(width:220, child:Card(child:Padding(padding:const EdgeInsets.all(16), child:Column(crossAxisAlignment:CrossAxisAlignment.start, children:[
    Text(label, style:TextStyle(color:color,fontWeight:FontWeight.w600)), const SizedBox(height:6), Text('₹${value.toStringAsFixed(2)}', style:Theme.of(context).textTheme.titleLarge),
  ]))));
  Widget _countMetric(String label,int value,Color color) => SizedBox(width:220, child:Card(child:Padding(padding:const EdgeInsets.all(16), child:Column(crossAxisAlignment:CrossAxisAlignment.start, children:[
    Text(label, style:TextStyle(color:color,fontWeight:FontWeight.w600)), const SizedBox(height:6), Text('$value', style:Theme.of(context).textTheme.titleLarge),
  ]))));
  void _closing() {
    final settled = _bills.where(_isToday).toList();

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
                            'TOTAL SALES',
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
                        '${settled.length} bills entered',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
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
                        'Total bills entered',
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
  late final Map<TextEditingController,FocusNode> _fieldFocus;
  final FocusNode _pdfFocus=FocusNode(debugLabel:'Save PDF');
  void _advanceFocus(TextEditingController current){
    const order=['gross','adjustment','zomato','swiggy','toing','phonePe','card','expenses','opening','actual','branch'];
    final controllers=<String,TextEditingController>{
      'gross':_gross,'adjustment':_adjustment,'zomato':_zomato,'swiggy':_swiggy,
      'toing':_toing,'phonePe':_phonePe,'card':_card,'expenses':_expenses,
      'opening':_opening,'actual':_actual,'branch':_branch,
    };
    final index=order.indexWhere((key)=>identical(controllers[key],current));
    if(index>=0&&index<order.length-1){
      _fieldFocus[controllers[order[index+1]]]?.requestFocus();
    }else{
      _pdfFocus.requestFocus();
    }
  }
  bool _loading=true;
  String get _dateKey=>_date.year.toString()+'-'+_date.month.toString().padLeft(2,'0')+'-'+_date.day.toString().padLeft(2,'0');
  double v(TextEditingController c)=>double.tryParse(c.text.trim())??0;
  double get _net=>v(_gross)-v(_adjustment);
  double get _digital=>v(_zomato)+v(_swiggy)+v(_toing)+v(_phonePe)+v(_card);
  double get _cashSales=>_net-_digital;
  double get _expected=>v(_opening)+_cashSales-v(_expenses);
  double get _difference=>v(_actual)-_expected;
  String money(double n)=>'Rs. '+n.toStringAsFixed(2);
  @override void initState(){
    super.initState();
    _fieldFocus={
      _gross:FocusNode(debugLabel:'Gross Sales'),
      _adjustment:FocusNode(debugLabel:'Adjusted Bill'),
      _zomato:FocusNode(debugLabel:'Zomato'),
      _swiggy:FocusNode(debugLabel:'Swiggy'),
      _toing:FocusNode(debugLabel:'Toing'),
      _phonePe:FocusNode(debugLabel:'PhonePe'),
      _card:FocusNode(debugLabel:'Card'),
      _expenses:FocusNode(debugLabel:'Cash Expenses'),
      _opening:FocusNode(debugLabel:'Opening Balance'),
      _actual:FocusNode(debugLabel:'Actual Cash'),
      _branch:FocusNode(debugLabel:'Outlet / Branch'),
    };
    for(final c in _fields){c.addListener(_changed);}
    _load();
  }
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
  Widget _input(String label,TextEditingController c,{bool text=false})=>SizedBox(
    width:double.infinity,height:58,
    child:TextField(
      controller:c,
      focusNode:_fieldFocus[c],
      autofocus:identical(c,_gross),
      textInputAction:TextInputAction.next,
      onSubmitted:(_)=>_advanceFocus(c),
      keyboardType:text?TextInputType.text:const TextInputType.numberWithOptions(decimal:true),
      decoration:InputDecoration(labelText:label+' *',border:const OutlineInputBorder(),filled:true,
        fillColor:const Color(0xFF202F2A),prefixText:text?null:'₹ ',
        contentPadding:const EdgeInsets.symmetric(horizontal:12,vertical:16))),
  );

  Widget _result(String label,double amount,{bool highlight=false})=>Container(
    width:double.infinity,height:58,padding:const EdgeInsets.symmetric(horizontal:13,vertical:8),
    alignment:Alignment.centerLeft,
    decoration:BoxDecoration(color:highlight?const Color(0xFF203C32):const Color(0xFF1B2925),
      borderRadius:BorderRadius.circular(12),border:Border.all(color:const Color(0xFF344740))),
    child:Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisAlignment:MainAxisAlignment.center,
      children:[Text(label,maxLines:1,overflow:TextOverflow.ellipsis,
        style:const TextStyle(color:Color(0xFFB8C8C1),fontSize:11)),const SizedBox(height:3),
        Text(money(amount),maxLines:1,overflow:TextOverflow.ellipsis,
          style:TextStyle(fontSize:highlight?16:14,fontWeight:FontWeight.w700,color:const Color(0xFFE7F0EC)))]),
  );

  Widget _section(String title,List<Widget> children)=>Card(
    margin:const EdgeInsets.only(bottom:10),
    child:Padding(padding:const EdgeInsets.all(14),
      child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text(title,style:const TextStyle(fontSize:15,fontWeight:FontWeight.w700,color:Color(0xFFE7F0EC))),
        const SizedBox(height:11),
        LayoutBuilder(builder:(context,constraints){
          const spacing=10.0;
          final columns=(constraints.maxWidth/250).floor().clamp(1,4);
          final width=(constraints.maxWidth-spacing*(columns-1))/columns;
          return Wrap(spacing:spacing,runSpacing:10,
            children:children.map((child)=>SizedBox(width:width,child:child)).toList());
        }),
      ])),
  );

  Map<String, dynamic> _snapshot() => {
    'date': _dateKey, 'savedAt': DateTime.now().toIso8601String(),
    'branch': _branch.text.trim(), 'gross': v(_gross), 'adjustment': v(_adjustment),
    'net': _net, 'zomato': v(_zomato), 'swiggy': v(_swiggy), 'toing': v(_toing),
    'phonePe': v(_phonePe), 'card': v(_card), 'digital': _digital, 'cashSales': _cashSales,
    'expenses': v(_expenses), 'opening': v(_opening), 'expected': _expected,
    'actual': v(_actual), 'difference': _difference,
    'status': _difference.abs() < 0.005 ? 'BALANCED' : _difference > 0 ? 'CASH EXCESS' : 'CASH SHORT',
  };

  Future<void> _addToHistory(Map<String, dynamic> entry) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('closing_sheet_history');
    final history = raw == null ? <Map<String, dynamic>>[] :
      (jsonDecode(raw) as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
    history.insert(0, entry);
    await prefs.setString('closing_sheet_history', jsonEncode(history));
  }

  Future<void> _clearAfterSave() async {
    for (final c in _fields) { c.clear(); }
    _branch.text = 'HMT KLAMASSERY';
    _opening.text = '2000';
    await _save();
    if (mounted) setState(() {});
  }

  Widget _historyLine(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(children: [
      Expanded(child: Text(label, style: const TextStyle(color: Color(0xFFB8C8C1)))),
      Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
    ]),
  );

  Future<void> _showHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('closing_sheet_history');
    final history = raw == null ? <Map<String, dynamic>>[] :
      (jsonDecode(raw) as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
    if (!mounted) return;
    await showDialog<void>(context: context, builder: (ctx) => AlertDialog(
      backgroundColor: const Color(0xFF1B2925),
      title: const Text('Closing History'),
      content: SizedBox(width: 620, height: 440,
        child: history.isEmpty ? const Center(child: Text('No saved closing records yet.')) :
        ListView.separated(
          itemCount: history.length,
          separatorBuilder: (_, __) => const Divider(color: Color(0xFF344740)),
          itemBuilder: (context, index) {
            final item = history[index];
            final dt = DateTime.tryParse(item['savedAt']?.toString() ?? '');
            final saved = dt == null ? '' : dt.toLocal().toString().substring(0, 16);
            final net = (item['net'] as num?)?.toDouble() ?? 0;
            final diff = (item['difference'] as num?)?.toDouble() ?? 0;
            return ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text((item['date'] ?? '') .toString() + ' • ' + (item['branch'] ?? '').toString()),
              subtitle: Text('Saved: ' + saved + '\nNet sales: ' + money(net) + ' • Difference: ' + money(diff)),
              isThreeLine: true,
              trailing: Text((item['status'] ?? '').toString()),
              onTap: () => showDialog<void>(context: ctx, builder: (detailCtx) => AlertDialog(
                backgroundColor: const Color(0xFF1B2925),
                title: Text('Closing • ' + (item['date'] ?? '').toString()),
                content: SizedBox(width: 420, child: SingleChildScrollView(child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _historyLine('Outlet', (item['branch'] ?? '').toString()),
                    _historyLine('Gross Sales', money((item['gross'] as num?)?.toDouble() ?? 0)),
                    _historyLine('Adjusted Bill', money((item['adjustment'] as num?)?.toDouble() ?? 0)),
                    _historyLine('Net Sales', money(net)),
                    _historyLine('Digital Collection', money((item['digital'] as num?)?.toDouble() ?? 0)),
                    _historyLine('Cash Sales', money((item['cashSales'] as num?)?.toDouble() ?? 0)),
                    _historyLine('Cash Expenses', money((item['expenses'] as num?)?.toDouble() ?? 0)),
                    _historyLine('Opening Balance', money((item['opening'] as num?)?.toDouble() ?? 0)),
                    _historyLine('Expected Cash', money((item['expected'] as num?)?.toDouble() ?? 0)),
                    _historyLine('Actual Cash', money((item['actual'] as num?)?.toDouble() ?? 0)),
                    _historyLine('Excess / (Short)', money(diff)),
                  ],
                ))),
                actions: [TextButton(onPressed: () => Navigator.pop(detailCtx), child: const Text('Close'))],
              )),
            );
          },
        )),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Done'))],
    ));
  }

  Future<void> _pdf() async {
    final entry = _snapshot();
    final doc = pw.Document();
    const darkGreen = PdfColor(0.07, 0.28, 0.22);
    const lightGreen = PdfColor(0.91, 0.96, 0.93);
    const border = PdfColor(0.82, 0.88, 0.84);
    pw.Widget sectionTitle(String title) => pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: pw.BoxDecoration(color: darkGreen, borderRadius: pw.BorderRadius.circular(4)),
      child: pw.Text(title, style: pw.TextStyle(color: PdfColors.white, fontSize: 10, fontWeight: pw.FontWeight.bold)),
    );
    pw.Widget amountCard(String label, double value) => pw.Expanded(child: pw.Container(
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(color: lightGreen, border: pw.Border.all(color: border), borderRadius: pw.BorderRadius.circular(5)),
      child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
        pw.Text(label, style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700)),
        pw.SizedBox(height: 5),
        pw.Text(money(value), style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold, color: darkGreen)),
      ]),
    ));
    pw.Widget dataTable(List<List<String>> rows) => pw.TableHelper.fromTextArray(
      data: rows,
      headerDecoration: const pw.BoxDecoration(color: lightGreen),
      headerStyle: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold, color: darkGreen),
      cellStyle: const pw.TextStyle(fontSize: 9),
      cellPadding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      border: pw.TableBorder.all(color: border, width: 0.5),
    );
    doc.addPage(pw.Page(pageFormat: PdfPageFormat.a4, margin: const pw.EdgeInsets.all(34),
      build: (ctx) => pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.stretch, children: [
        pw.Container(padding: const pw.EdgeInsets.all(18),
          decoration: pw.BoxDecoration(color: darkGreen, borderRadius: pw.BorderRadius.circular(8)),
          child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
            pw.Text('THAALBOOK', style: pw.TextStyle(color: PdfColors.white, fontSize: 10, letterSpacing: 2, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 7),
            pw.Text('DAILY SALES & CASH CLOSING', style: pw.TextStyle(color: PdfColors.white, fontSize: 19, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 7),
            pw.Text('Outlet: ' + _branch.text.trim() + '     Date: ' + _dateKey, style: const pw.TextStyle(color: PdfColors.white, fontSize: 9)),
          ])),
        pw.SizedBox(height: 16),
        pw.Row(children: [amountCard('GROSS SALES', v(_gross)), pw.SizedBox(width: 8), amountCard('NET SALES', _net), pw.SizedBox(width: 8), amountCard('DIGITAL COLLECTION', _digital)]),
        pw.SizedBox(height: 17), sectionTitle('SALES SUMMARY'), pw.SizedBox(height: 5),
        dataTable([['Description', 'Amount'], ['Gross Sales', money(v(_gross))], ['Adjusted Bill', money(v(_adjustment))], ['Net Sales', money(_net)]]),
        pw.SizedBox(height: 14), sectionTitle('PAYMENT COLLECTIONS'), pw.SizedBox(height: 5),
        dataTable([['Collection Mode', 'Amount'], ['Zomato', money(v(_zomato))], ['Swiggy', money(v(_swiggy))], ['Toing', money(v(_toing))], ['PhonePe', money(v(_phonePe))], ['Card', money(v(_card))], ['TOTAL DIGITAL COLLECTION', money(_digital)]]),
        pw.SizedBox(height: 14), sectionTitle('CASH RECONCILIATION'), pw.SizedBox(height: 5),
        dataTable([['Description', 'Amount'], ['Cash Sales', money(_cashSales)], ['Cash Expenses', money(v(_expenses))], ['Opening Balance', money(v(_opening))], ['Expected Cash in Hand', money(_expected)], ['Actual Cash in Hand', money(v(_actual))], ['Cash Excess / (Short)', money(_difference)]]),
        pw.SizedBox(height: 12),
        pw.Container(padding: const pw.EdgeInsets.all(12), decoration: pw.BoxDecoration(color: lightGreen, border: pw.Border.all(color: border), borderRadius: pw.BorderRadius.circular(5)),
          child: pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
            pw.Text('CASH CLOSING STATUS', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: darkGreen)),
            pw.Text(entry['status'].toString(), style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold, color: darkGreen)),
          ])),
        pw.Spacer(), pw.Divider(color: border),
        pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
          pw.Text('Prepared by: ____________________', style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700)),
          pw.Text('Verified by: ____________________', style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700)),
        ]),
        pw.SizedBox(height: 8), pw.Center(child: pw.Text('Generated by ThaalBook', style: const pw.TextStyle(fontSize: 7, color: PdfColors.grey600))),
      ]),
    ));
    final location = await getSaveLocation(suggestedName: 'ThaalBook_Closing_' + _dateKey + '.pdf');
    if (location == null) return;
    final filePath = location.path;
    await File(filePath).writeAsBytes(await doc.save());
    await _addToHistory(entry);
    await _clearAfterSave();
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Closing saved and PDF created: ' + filePath)));
  }
  @override void dispose(){
    for(final c in _fields){c.removeListener(_changed);c.dispose();}
    for(final node in _fieldFocus.values){node.dispose();}
    _pdfFocus.dispose();
    super.dispose();
  }
  @override Widget build(BuildContext context){
    if(_loading)return const Center(child:CircularProgressIndicator());
    final status=_difference.abs()<0.005?'BALANCED':_difference>0?'CASH EXCESS':'CASH SHORT';
    return ListView(padding:const EdgeInsets.all(14),children:[
      Wrap(alignment:WrapAlignment.spaceBetween,crossAxisAlignment:WrapCrossAlignment.center,
        spacing:8,runSpacing:8,children:[
          const Text('Daily Sales & Cash Closing',style:TextStyle(fontSize:22,fontWeight:FontWeight.w700,color:Color(0xFFE7F0EC))),
          Wrap(spacing:8,runSpacing:8,children:[
            OutlinedButton.icon(onPressed:_pickDate,icon:const Icon(Icons.calendar_month),label:Text(_dateKey)),
            OutlinedButton.icon(onPressed:_showHistory,icon:const Icon(Icons.history),label:const Text('History')),
            FilledButton.icon(focusNode:_pdfFocus,onPressed:_pdf,icon:const Icon(Icons.picture_as_pdf),label:const Text('Save PDF')),
          ]),
        ]),
      const Padding(padding:EdgeInsets.only(top:4,bottom:10),
        child:Text('* Manual entry required  •  Calculated fields update automatically',style:TextStyle(fontSize:12,color:Color(0xFFB8C8C1)))),
      _section('OUTLET DETAILS',[_input('Outlet / Branch',_branch,text:true)]),
      _section('SALES SUMMARY',[_input('Gross Sales',_gross),_input('Adjusted Bill',_adjustment),_result('Net Sales',_net,highlight:true)]),
      _section('COLLECTIONS',[_input('Zomato',_zomato),_input('Swiggy',_swiggy),_input('Toing',_toing),_input('PhonePe',_phonePe),_input('Card',_card),_result('Total Digital Collection',_digital,highlight:true)]),
      _section('CASH RECONCILIATION',[_result('Net Sales',_net),_result('Cash Sales',_cashSales,highlight:true),_input('Cash Expenses',_expenses),_input('Opening Balance',_opening),_result('Expected Cash in Hand',_expected,highlight:true),_input('Actual Cash in Hand',_actual),_result('Cash Excess / (Short)',_difference)]),
      Card(margin:const EdgeInsets.only(bottom:10),
        child:Padding(padding:const EdgeInsets.symmetric(horizontal:16,vertical:13),
          child:Row(children:[
            const Expanded(child:Text('CASH CLOSING STATUS',style:TextStyle(fontWeight:FontWeight.w700))),
            Text(status,style:TextStyle(color:status=='BALANCED'?Colors.green:Colors.deepOrange,fontWeight:FontWeight.w800,fontSize:15)),
          ]))),
    ]);
  }
}
