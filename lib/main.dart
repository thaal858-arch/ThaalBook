import 'dart:convert';
import 'dart:io';
import 'package:file_selector/file_selector.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
        primary: Color(0xFF4DA3FF),
        onPrimary: Color(0xFF001A33),
        secondary: Color(0xFF4DA3FF),
        onSecondary: Color(0xFF001A33),
        error: Color(0xFFFF6B8A),
        onError: Color(0xFF310909),
        surface: Color(0xFF080808),
        onSurface: Color(0xFFF5F5F5),
        surfaceContainerLowest: Color(0xFF000000),
        surfaceContainerLow: Color(0xFF0A0A0A),
        surfaceContainer: Color(0xFF101010),
        surfaceContainerHigh: Color(0xFF181818),
        surfaceContainerHighest: Color(0xFF202020),
        outline: Color(0xFF555555),
        outlineVariant: Color(0xFF333333),
        shadow: Colors.black,
        scrim: Colors.black,
        inverseSurface: Color(0xFFE7F2ED),
        onInverseSurface: Color(0xFF182520),
        inversePrimary: Color(0xFF6244A8),
        tertiary: Color(0xFFFFB86B),
        onTertiary: Color(0xFF39200A),
      ),
      scaffoldBackgroundColor: const Color(0xFF000000),
      canvasColor: const Color(0xFF000000),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF050505),
        foregroundColor: Color(0xFFF5F5F5),
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: const Color(0xFF101010),
        surfaceTintColor: Colors.transparent,
        elevation: 24,
        shadowColor: Colors.black54,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: Color(0xFF333333), width: 1),
        ),
        titleTextStyle: const TextStyle(color: Color(0xFFF3F0FF), fontSize: 21, fontWeight: FontWeight.w600),
        contentTextStyle: const TextStyle(color: Color(0xFFD7D3E8), fontSize: 14),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF111111),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        labelStyle: const TextStyle(color: Color(0xFFE0E0E0)),
        hintStyle: const TextStyle(color: Color(0xFF888888)),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFF444444))),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFF444444))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFF4DA3FF), width: 1.6)),
      ),
      cardTheme: CardThemeData(
        color: const Color(0xFF101010),
        surfaceTintColor: Colors.transparent,
        elevation: 5,
        shadowColor: Colors.black26,
        margin: const EdgeInsets.symmetric(vertical: 5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: const BorderSide(color: Color(0xFF292929))),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF4DA3FF), foregroundColor: const Color(0xFF25183F),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)), padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14))),
      filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(
        backgroundColor: const Color(0xFF4DA3FF), foregroundColor: const Color(0xFF25183F),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)), padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13))),
      textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(
        foregroundColor: const Color(0xFFD1BEFF), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)))),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: const Color(0xFF202020), contentTextStyle: const TextStyle(color: Color(0xFFF3F0FF)),
        behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
      dividerTheme: const DividerThemeData(color: Color(0x444F4A78), thickness: 1),
    ),
    home: const DaybookPage(),
  );
}

class _TableLegend extends StatelessWidget {
  const _TableLegend({required this.color, required this.label});
  final Color color;
  final String label;
  @override Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [Container(width: 11, height: 11, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3), border: Border.all(color: Colors.white38))), const SizedBox(width: 5), Text(label, style: const TextStyle(fontSize: 11, color: Colors.white70))]);
}

class Bill {
  Bill({required this.number, required this.amount, required this.mode, required this.time,
    this.status = 'Pending', this.cancelReason = '', this.orderType = 'On Store', this.payments = const {}, this.editCount = 0, this.items = const [], this.area = '', this.table = '', this.customerName = '', this.customerMobile = '', this.customerAddress = '', this.customerLocality = '', this.orderNote = ''});
  final String number;
  double amount;
  String mode;
  final String time;
  String status;
  String cancelReason;
  String orderType;
  Map<String, double> payments;
  int editCount;
  List<Map<String, dynamic>> items;
  String area;
  String table;
  String customerName;
  String customerMobile;
  String customerAddress;
  String customerLocality;
  String orderNote;
  Map<String, dynamic> toJson() => {'number': number, 'amount': amount, 'mode': mode, 'payments': payments,
    'time': time, 'status': status, 'cancelReason': cancelReason, 'orderType': orderType, 'editCount': editCount, 'items': items, 'area': area, 'table': table,
    'customerName': customerName, 'customerMobile': customerMobile, 'customerAddress': customerAddress, 'customerLocality': customerLocality, 'orderNote': orderNote};
  factory Bill.fromJson(Map<String, dynamic> j) => Bill(
    number: j['number'], amount: (j['amount'] as num).toDouble(), mode: j['mode'],
    time: j['time'], status: j['status'] ?? 'Pending', cancelReason: j['cancelReason'] ?? '', orderType: j['orderType'] ?? 'On Store', payments: (j['payments'] as Map?)?.map((k,v) => MapEntry(k.toString(), (v as num).toDouble())) ?? {}, editCount: (j['editCount'] as num?)?.toInt() ?? 0, items: (j['items'] as List?)?.map((e) => Map<String, dynamic>.from(e as Map)).toList() ?? [], area: j['area']?.toString() ?? '', table: j['table']?.toString() ?? '', customerName: j['customerName']?.toString() ?? '', customerMobile: j['customerMobile']?.toString() ?? '', customerAddress: j['customerAddress']?.toString() ?? '', customerLocality: j['customerLocality']?.toString() ?? '', orderNote: j['orderNote']?.toString() ?? '');
}

class DaybookPage extends StatefulWidget {
  const DaybookPage({super.key});
  @override
  State<DaybookPage> createState() => _DaybookPageState();
}

class _DaybookPageState extends State<DaybookPage> {
  final List<Bill> _bills = [];
  final List<Map<String, dynamic>> _kotOrders = [];
  String? _activeKotId;
  final List<Map<String, dynamic>> _menuItems = [];
  final Map<String, int> _cart = {};
  final List<Map<String, dynamic>> _tableAreas = [];
  String _selectedArea = '';
  String _selectedTable = '';
  String _billingOrderType = 'Dine In';
  final TextEditingController _discountController = TextEditingController(text: '0');
  final TextEditingController _customerNameController = TextEditingController();
  final TextEditingController _customerMobileController = TextEditingController();
  final TextEditingController _customerAddressController = TextEditingController();
  final TextEditingController _customerLocalityController = TextEditingController();
  final TextEditingController _orderNoteController = TextEditingController();
  final TextEditingController _deliveryChargeController = TextEditingController(text: '0');
  final TextEditingController _containerChargeController = TextEditingController(text: '0');
  final TextEditingController _tipController = TextEditingController(text: '0');
  String _selectedMenuItem = '';
  final TextEditingController _billingQtyController = TextEditingController(text: '1');
  final FocusNode _billingQtyFocusNode = FocusNode();
  FocusNode? _billingSearchFocusNode;
  TextEditingController? _billingSearchController;
  final List<String> _modes = ['Cash', 'UPI', 'Card', 'Swiggy', 'Zomato', 'Bank Transfer', 'Credit', 'Others'];
  String _mode = 'Cash';
  String _orderType = 'On Store';
  Map<String, dynamic>? _shopDay;
  bool _loading = true;
  int _selectedIndex = 0;
  String _billSearch = '';
  DateTime _reportDate = DateTime.now();
  TimeOfDay _reportFrom = const TimeOfDay(hour: 0, minute: 0);
  TimeOfDay _reportTo = const TimeOfDay(hour: 23, minute: 59);
  DateTime _dashboardFromDate = DateTime.now();
  DateTime _dashboardToDate = DateTime.now();
  TimeOfDay _dashboardFromTime = const TimeOfDay(hour: 0, minute: 0);
  TimeOfDay _dashboardToTime = const TimeOfDay(hour: 23, minute: 59);

  @override
  void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    final dayRaw = p.getString('active_shop_day');
    if (dayRaw != null) _shopDay = Map<String, dynamic>.from(jsonDecode(dayRaw) as Map);
    final menuRaw = p.getString('pos_menu_items') ?? '[]';
    _menuItems.addAll((jsonDecode(menuRaw) as List).map((e) => Map<String, dynamic>.from(e as Map)));
    final areasRaw = p.getString('pos_table_areas');
    if (areasRaw != null) { _tableAreas.addAll((jsonDecode(areasRaw) as List).map((e) => Map<String, dynamic>.from(e as Map))); }
    else { _tableAreas.add({'name': 'Main Hall', 'tables': List<String>.generate(10, (i) => 'Table ${i + 1}')}); }
    if (_tableAreas.isNotEmpty) _selectedArea = _tableAreas.first['name'].toString();
    final kotRaw = p.getString('pos_kot_orders') ?? '[]';
    _kotOrders.addAll((jsonDecode(kotRaw) as List).map((e) => Map<String, dynamic>.from(e as Map)));
    final raw = p.getString('bills') ?? '[]';
    final list = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
    if (!mounted) return;
    setState(() { _bills.addAll(list.map(Bill.fromJson)); _loading = false; });
  }
  Future<void> _saveKotOrders() async {
    final p = await SharedPreferences.getInstance();
    await p.setString('pos_kot_orders', jsonEncode(_kotOrders));
  }
  Future<void> _saveMenuItems() async {
    final p = await SharedPreferences.getInstance();
    await p.setString('pos_menu_items', jsonEncode(_menuItems));
  }
  Future<void> _saveTableAreas() async {
    final p = await SharedPreferences.getInstance();
    await p.setString('pos_table_areas', jsonEncode(_tableAreas));
  }
  Future<void> _manageTableAreas() async {
    final a = TextEditingController(); final t = TextEditingController();
    await showDialog<void>(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, refresh) => AlertDialog(
      title: const Text('Manage Areas & Tables'),
      content: SizedBox(width: 420, child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [Expanded(child: TextField(controller: a, decoration: const InputDecoration(labelText: 'New area name'))), IconButton(onPressed: () { final n=a.text.trim(); if(n.isNotEmpty && !_tableAreas.any((x)=>x['name']==n)) refresh(() { _tableAreas.add({'name':n,'tables':<String>[]}); _selectedArea=n; a.clear(); }); }, icon: const Icon(Icons.add_circle))]),
        for (final area in _tableAreas) ...[
          ListTile(dense:true, contentPadding:EdgeInsets.zero, title:Text(area['name'].toString()), trailing:IconButton(icon:const Icon(Icons.delete_outline), onPressed:()=>refresh(() { _tableAreas.remove(area); if(_selectedArea==area['name']) { _selectedArea=_tableAreas.isEmpty?'':_tableAreas.first['name'].toString(); _selectedTable=''; } }))),
          Wrap(spacing:6, children:[for(final item in area['tables'] as List) InputChip(label:Text(item.toString()), onDeleted:()=>refresh(()=> (area['tables'] as List).remove(item)))]),
          Row(children:[Expanded(child:TextField(controller:t, decoration:InputDecoration(hintText:'Add table to ${area['name']}'))), IconButton(onPressed:(){ final n=t.text.trim(); final list=area['tables'] as List; if(n.isNotEmpty&&!list.contains(n)) refresh(() { list.add(n); t.clear(); }); }, icon:const Icon(Icons.add_circle))]),
          const Divider(),
        ],
      ]))),
      actions:[TextButton(onPressed:()=>Navigator.pop(ctx), child:const Text('Cancel')), FilledButton(onPressed:() async { await _saveTableAreas(); if(mounted)setState((){}); if(ctx.mounted)Navigator.pop(ctx); }, child:const Text('Save'))],
    )));
    a.dispose(); t.dispose();
  }
  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    await p.setString('bills', jsonEncode(_bills.map((b) => b.toJson()).toList()));
  }
  String get _today => '${DateTime.now().year}-${DateTime.now().month.toString().padLeft(2, '0')}-${DateTime.now().day.toString().padLeft(2, '0')}';
  bool _isToday(Bill b) => b.time.startsWith(_today);
  String _stamp(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')} ${TimeOfDay.fromDateTime(d).format(context)}';
  double get _sales => _bills.where(_isToday).fold(0, (s,b) => s+b.amount);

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
    final accepted = await showDialog<String>(context: context, builder: (ctx) => AlertDialog(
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
    String mode = _modes.contains(_mode) ? _mode : 'Cash';
    final saved = await showDialog<bool>(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, refresh) => AlertDialog(
      title: Text('Bill $number'),
      content: SizedBox(width: 420, child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Text('ORDER TYPE', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 0.6)),
        const SizedBox(height: 9),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final item in const [
            ('On Store', Color(0xFF16C7D9)),
            ('Swiggy', Color(0xFFFFC247)),
            ('Zomato', Color(0xFFFF5364)),
            ('Toing', Color(0xFF4BCB78)),
          ])
            ChoiceChip(
              label: Text(item.$1, style: TextStyle(
                fontWeight: FontWeight.w800,
                color: order == item.$1 ? const Color(0xFF080808) : item.$2,
              )),
              selected: order == item.$1,
              selectedColor: item.$2,
              backgroundColor: const Color(0xFF151515),
              side: BorderSide(color: item.$2, width: 1.2),
              onSelected: (_) => refresh(() {
                order = item.$1;
                splitPayment = false;
                mode = order == 'On Store' ? 'Cash' : 'Online Paid';
              }),
            ),
        ]),
        const SizedBox(height: 16),
        TextField(controller: amountController, autofocus: true, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Bill amount (₹)', border: OutlineInputBorder())),
        const SizedBox(height: 12),
        if (order == 'On Store') ...[
          const Text('PAYMENT METHOD', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 0.5)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final item in const ['Cash','Card','UPI','Split Payment'])
              ChoiceChip(
                label: Text(item, style: const TextStyle(fontWeight: FontWeight.w800)),
                selected: item == 'Split Payment' ? splitPayment : (!splitPayment && mode == item),
                onSelected: (_) => refresh(() {
                  splitPayment = item == 'Split Payment';
                  if (!splitPayment) mode = item;
                }),
              ),
          ]),
          const SizedBox(height: 8),
          if (splitPayment) ...[
            for (final method in const ['Cash','Card','UPI'])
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
      actions: [TextButton(onPressed: () => Navigator.pop(ctx, 'cancel'), child: const Text('Cancel')),
        OutlinedButton(onPressed: () => Navigator.pop(ctx, 'save'), child: const Text('Save Only')),
        FilledButton(onPressed: () => Navigator.pop(ctx, 'print'), child: const Text('Save & Print Bill'))],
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
  Future<void> _editBill(Bill bill) async {
    if (bill.editCount >= 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('This bill has already been edited 3 times.')),
      );
      return;
    }
    final amountController = TextEditingController(text: bill.amount.toStringAsFixed(2));
    final paymentControllers = <String, TextEditingController>{};
    for (final entry in bill.payments.entries) {
      paymentControllers[entry.key] = TextEditingController(text: entry.value.toStringAsFixed(2));
    }
    String order = bill.orderType;
    String mode = bill.mode == 'Online Paid' ? 'Cash' : (bill.payments.length > 1 ? 'Split Payment' : bill.mode);
    bool splitPayment = bill.orderType == 'On Store' && bill.payments.length > 1;
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, refresh) => AlertDialog(
          title: Text('Edit Bill ${bill.number}'),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Edits used: ${bill.editCount}/3',
                    style: Theme.of(ctx).textTheme.bodySmall),
                  const SizedBox(height: 10),
                  const Text('ORDER TYPE', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 0.6)),
                  const SizedBox(height: 9),
                  Wrap(spacing: 8, runSpacing: 8, children: [
                    for (final item in const [
                      ('On Store', Color(0xFF16C7D9)),
                      ('Swiggy', Color(0xFFFFC247)),
                      ('Zomato', Color(0xFFFF5364)),
                      ('Toing', Color(0xFF4BCB78)),
                    ])
                      ChoiceChip(
                        label: Text(item.$1, style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: order == item.$1 ? const Color(0xFF080808) : item.$2,
                        )),
                        selected: order == item.$1,
                        selectedColor: item.$2,
                        backgroundColor: const Color(0xFF151515),
                        side: BorderSide(color: item.$2, width: 1.2),
                        onSelected: (_) => refresh(() {
                          order = item.$1;
                          splitPayment = false;
                          mode = order == 'On Store' ? 'Cash' : 'Online Paid';
                        }),
                      ),
                  ]),
                  const SizedBox(height: 12),
                  TextField(
                    controller: amountController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'Bill amount (₹)', border: OutlineInputBorder()),
                  ),
                  if (order == 'On Store') ...[
                    const SizedBox(height: 12),
                    const Text('PAYMENT METHOD', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 0.5)),
                    const SizedBox(height: 8),
                    Wrap(spacing: 8, runSpacing: 8, children: [
                      for (final item in const ['Cash','Card','UPI','Split Payment'])
                        ChoiceChip(
                          label: Text(item, style: const TextStyle(fontWeight: FontWeight.w800)),
                          selected: item == 'Split Payment' ? splitPayment : (!splitPayment && mode == item),
                          onSelected: (_) => refresh(() {
                            splitPayment = item == 'Split Payment';
                            if (!splitPayment) mode = item;
                          }),
                        ),
                    ]),
                    if (splitPayment)
                      for (final method in const ['Cash','Card','UPI'])
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: TextField(
                            controller: paymentControllers.putIfAbsent(method, () => TextEditingController()),
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: InputDecoration(labelText: '$method amount (₹)', border: const OutlineInputBorder()),
                          ),
                        ),
                  ] else
                    const Padding(
                      padding: EdgeInsets.all(12),
                      child: Text('Online Paid • Payment method is managed by the platform.'),
                    ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Save changes')),
          ],
        ),
      ),
    );
    final amount = double.tryParse(amountController.text.trim());
    final breakdown = <String,double>{};
    if (order != 'On Store') {
      if (amount != null) breakdown[order] = amount;
      mode = 'Online Paid';
    } else if (splitPayment) {
      for (final entry in paymentControllers.entries) {
        final value = double.tryParse(entry.value.text.trim()) ?? 0;
        if (value > 0) breakdown[entry.key] = value;
      }
      mode = breakdown.keys.join(' + ');
    } else if (amount != null) {
      breakdown[mode] = amount;
    }
    for (final controller in paymentControllers.values) { controller.dispose(); }
    amountController.dispose();
    if (saved != true || amount == null || amount <= 0 || !mounted) return;
    final allocated = breakdown.values.fold<double>(0, (a,b) => a+b);
    if (order == 'On Store' && splitPayment &&
        (breakdown.isEmpty || (allocated - amount).abs() > 0.009)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Payment amounts must add up to the bill amount.')),
      );
      return;
    }
    setState(() {
      bill.amount = amount;
      bill.orderType = order;
      bill.mode = mode;
      bill.payments = breakdown;
      bill.editCount++;
    });
    await _save();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Bill ${bill.number} updated (${bill.editCount}/3 edits used).')),
    );
  }

  String _billPaymentLabel(Bill bill) {
    if (bill.orderType == 'Dine In' && bill.table.isNotEmpty) return 'Dine In • ${bill.area} • ${bill.table}';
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
          TextField(
            keyboardType: TextInputType.number,
            onChanged: (value) => setState(() => _billSearch = value.trim()),
            decoration: InputDecoration(
              hintText: 'Search bill number...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _billSearch.isEmpty ? null : IconButton(
                tooltip: 'Clear search',
                icon: const Icon(Icons.close),
                onPressed: () => setState(() => _billSearch = ''),
              ),
              filled: true,
              fillColor: const Color(0xFF111111),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          const SizedBox(height: 12),
          LayoutBuilder(builder: (context, constraints) {
            final visibleNumbers = List<int>.generate(500, (i) => first + i)
                .where((number) => number.toString().contains(_billSearch))
                .toList();
            const gap = 8.0;
            final width = (constraints.maxWidth - gap * 5) / 6;
            return GridView.builder(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
              itemCount: visibleNumbers.length, gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 8, crossAxisSpacing: gap, mainAxisSpacing: gap, childAspectRatio: 1.15),
              itemBuilder: (context, index) {
                final number = visibleNumbers[index];
                final bill = _bills.where((b) => b.number == number.toString()).firstOrNull;
                final orderColor = bill == null ? const Color(0xFF9AA6A1) : _orderTypeColor(bill.orderType);
                return SizedBox(width: width, child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.all(3),
                    foregroundColor: orderColor,
                    backgroundColor: bill == null ? const Color(0xFF080808) : switch (bill.orderType) {
                       'On Store' => const Color(0xFF073A3A),
                       'Swiggy' => const Color(0xFF403000),
                       'Zomato' => const Color(0xFF420F16),
                       'Toing' => const Color(0xFF10351C),
                       _ => const Color(0xFF151515),
                     },
                    side: BorderSide(color: bill == null ? const Color(0xFF66716C) : orderColor, width: bill == null ? 1 : 1.5),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                  onPressed: bill == null ? () => _openGeneratedBill(number) : () => _editBill(bill),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    FittedBox(fit: BoxFit.scaleDown, child: Text('$number', style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: Color(0xFFFFFFFF), letterSpacing: 0.3))),
                    if (bill != null) ...[
                      FittedBox(fit: BoxFit.scaleDown, child: Text('₹${bill.amount.toStringAsFixed(0)}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Color(0xFFFFFFFF)))),
                      FittedBox(fit: BoxFit.scaleDown, child: Text(_billPaymentLabel(bill), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFFEAEAEA)), maxLines: 1, overflow: TextOverflow.ellipsis)),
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
  void dispose() { _discountController.dispose(); super.dispose(); }

  Future<void> _addMenuItem({Map<String, dynamic>? existing}) async {
    final name = TextEditingController(text: existing?['name']?.toString() ?? '');
    final category = TextEditingController(text: existing?['category']?.toString() ?? '');
    final code = TextEditingController(text: existing?['shortCode']?.toString() ?? '');
    final code2 = TextEditingController(text: existing?['shortCode2']?.toString() ?? '');
    final price = TextEditingController(text: existing?['price']?.toString() ?? '');
    final description = TextEditingController(text: existing?['description']?.toString() ?? '');
    final tax = TextEditingController(text: existing?['tax']?.toString() ?? '0');
    String choice = existing?['choice']?.toString() ?? 'Veg';
    final orderTypes = <String>{...(existing?['orderTypes'] as List? ?? const ['Delivery', 'Pickup', 'Dine In']).map((e) => e.toString())};
    bool variations = existing?['hasVariations'] == true;
    final categories = <String>['Starters', 'Main Course', 'Breads', 'Rice & Biryani', 'Snacks', 'Beverages', 'Desserts', 'Other'];
    if (category.text.isEmpty) category.text = categories.last;
    final saved = await showDialog<bool>(context: context, barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(builder: (ctx, refresh) => AlertDialog(
        title: Row(children: [
          Expanded(child: Text(existing == null ? 'Add Menu Item' : 'Edit Menu Item')),
          Text('1 Item', style: TextStyle(fontSize: 12, color: Theme.of(ctx).colorScheme.primary)),
        ]),
        content: SizedBox(width: 760, child: SingleChildScrollView(child: Column(
          mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(width: double.infinity, padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Theme.of(ctx).colorScheme.primaryContainer.withOpacity(.18),
                borderRadius: BorderRadius.circular(8)),
              child: const Text('Create items for your restaurant menu. Select the order types where this item is available.',
                style: TextStyle(fontSize: 12))),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(child: TextField(controller: name, decoration: const InputDecoration(labelText: 'Name *', border: OutlineInputBorder()))),
              const SizedBox(width: 12),
              Expanded(child: DropdownButtonFormField<String>(
                value: categories.contains(category.text) ? category.text : 'Other',
                decoration: const InputDecoration(labelText: 'Category *', border: OutlineInputBorder()),
                items: categories.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                onChanged: (v) => refresh(() => category.text = v ?? 'Other'))),
            ]),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: TextField(controller: code, decoration: const InputDecoration(labelText: 'Short Code *', border: OutlineInputBorder()))),
              const SizedBox(width: 12),
              Expanded(child: TextField(controller: code2, decoration: const InputDecoration(labelText: 'Short Code 2', border: OutlineInputBorder()))),
            ]),
            const SizedBox(height: 16),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Choice *', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                Wrap(spacing: 6, children: [
                  for (final c in ['Veg', 'Non-Veg', 'Egg'])
                    ChoiceChip(label: Text(c), selected: choice == c, onSelected: (_) => refresh(() => choice = c)),
                ]),
              ])),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Order Type *', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                Wrap(spacing: 6, children: [
                  for (final t in ['Delivery', 'Pickup', 'Dine In'])
                    FilterChip(label: Text(t), selected: orderTypes.contains(t),
                      onSelected: (v) => refresh(() { if (v) { orderTypes.add(t); } else { orderTypes.remove(t); } })),
                ]),
              ])),
            ]),
            const SizedBox(height: 12),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: TextField(controller: price, keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Price (₹) *', border: OutlineInputBorder()))),
              const SizedBox(width: 12),
              Expanded(child: TextField(controller: description, maxLines: 3,
                decoration: const InputDecoration(labelText: 'Description', border: OutlineInputBorder()))),
            ]),
            const SizedBox(height: 12),
            TextField(controller: tax, keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Item wise Tax (%) *', border: OutlineInputBorder())),
            const SizedBox(height: 8),
            SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('This item has Variations'),
              value: variations, onChanged: (v) => refresh(() => variations = v)),
            if (variations) const Text('Variation pricing can be configured later from menu management.',
              style: TextStyle(fontSize: 12, color: Colors.white60)),
          ]))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Save')),
        ],
      )));
    final itemPrice = double.tryParse(price.text.trim());
    final taxValue = double.tryParse(tax.text.trim());
    if (saved == true && name.text.trim().isNotEmpty && code.text.trim().isNotEmpty &&
        itemPrice != null && itemPrice > 0 && taxValue != null && taxValue >= 0 &&
        orderTypes.isNotEmpty && mounted) {
      setState(() {
        final data = <String, dynamic>{
          'name': name.text.trim(), 'price': itemPrice, 'category': category.text,
          'shortCode': code.text.trim(), 'shortCode2': code2.text.trim(),
          'choice': choice, 'orderTypes': orderTypes.toList(), 'description': description.text.trim(),
          'tax': taxValue, 'hasVariations': variations,
        };
        if (existing == null) {
          _menuItems.add(data);
        } else {
          existing.addAll(data);
        }
      });
      await _saveMenuItems();
    } else if (saved == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Enter item name, short code, valid price and tax, and select at least one order type.')));
    }
    name.dispose(); category.dispose(); code.dispose(); code2.dispose();
    price.dispose(); description.dispose(); tax.dispose();
  }

  Future<void> _savePosBill({bool printKot = false}) async {
    if (_shopDay == null || _shopDay!['endAt'] != null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please begin an active shop day first.')));
      return;
    }
    if (_cart.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Add at least one item to the bill.')));
      return;
    }
    final subtotal = _cart.entries.fold<double>(0, (sum, e) {
      final item = _menuItems.firstWhere((m) => m['name'] == e.key);
      final price = (item['price'] as num).toDouble();
      final tax = (item['tax'] as num?)?.toDouble() ?? 0;
      return sum + price * e.value + price * e.value * tax / 100;
    });
    final discount = double.tryParse(_discountController.text.trim()) ?? 0;
    if (discount < 0 || discount > subtotal || subtotal - discount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter a valid discount amount and keep the grand total above zero.')));
      return;
    }
    final deliveryCharge = double.tryParse(_deliveryChargeController.text.trim()) ?? 0;
    final containerCharge = double.tryParse(_containerChargeController.text.trim()) ?? 0;
    final tipAmount = double.tryParse(_tipController.text.trim()) ?? 0;
    if (deliveryCharge < 0 || containerCharge < 0 || tipAmount < 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Charges and tip cannot be negative.')));
      return;
    }
    final total = subtotal - discount + (_billingOrderType == 'Delivery' ? deliveryCharge : 0) + containerCharge + tipAmount;
    String order = _billingOrderType;
    String mode = 'Cash';
    bool split = false;
    String area = _selectedArea;
    String table = _selectedTable;
    final cash = TextEditingController();
    final card = TextEditingController();
    final upi = TextEditingController();
    final accepted = await showDialog<bool>(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, refresh) => AlertDialog(
      title: const Text('Complete Bill'),
      content: SizedBox(width: 400, child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text('Grand Total  ₹${total.toStringAsFixed(2)}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const Text('BILL DETAILS', style: TextStyle(fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        ..._cart.entries.map((e) {
          final item = _menuItems.firstWhere((m) => m['name'] == e.key);
          final unit = (item['price'] as num).toDouble();
          final taxRate = (item['tax'] as num?)?.toDouble() ?? 0;
          final lineTotal = unit * e.value * (1 + taxRate / 100);
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(children: [
              Expanded(child: Text('${e.key}  × ${e.value}')),
              Text('₹${lineTotal.toStringAsFixed(2)}'),
            ]),
          );
        }),
        const Divider(),
        _billSummaryRow('Subtotal (incl. item tax)', subtotal),
        _billSummaryRow('Discount', -discount),
        if (order == 'Delivery' && deliveryCharge > 0) _billSummaryRow('Delivery charge', deliveryCharge),
        if (containerCharge > 0) _billSummaryRow('Container charge', containerCharge),
        if (tipAmount > 0) _billSummaryRow('Tip', tipAmount),
        const Divider(),

        const SizedBox(height: 14),
        const Text('ORDER TYPE'),
        Wrap(spacing: 6, runSpacing: 6, children: ['Dine In','Pickup','Delivery'].map((v) => ChoiceChip(label: Text(v), selected: order == v, onSelected: (_) => refresh(() { order = v; split = false; mode = 'Cash'; if (v != 'Dine In') table = ''; }))).toList()),
        if (order == 'Dine In') ...[
          const SizedBox(height: 10),
          const Text('AREA & TABLE', style: TextStyle(fontWeight: FontWeight.w700)),
          DropdownButton<String>(isExpanded: true, value: _tableAreas.any((a) => a['name'] == area) ? area : null, hint: const Text('Select area'), items: _tableAreas.map((a) => DropdownMenuItem<String>(value: a['name'].toString(), child: Text(a['name'].toString()))).toList(), onChanged: (v) => refresh(() { area = v ?? ''; table = ''; })),
          Wrap(spacing: 6, children: [if (area.isNotEmpty) for (final t in ((_tableAreas.firstWhere((a) => a['name'] == area)['tables']) as List)) ChoiceChip(label: Text(t.toString()), selected: table == t.toString(), onSelected: (_) => refresh(() => table = t.toString()))]),
          if (area.isEmpty || table.isEmpty) const Text('Select an area and table to continue.', style: TextStyle(color: Colors.orangeAccent)),
        ],
        const SizedBox(height: 12),
        const Text('PAYMENT METHOD'),
        Wrap(spacing: 6, children: ['Cash','Card','UPI','Split Payment'].map((v) => ChoiceChip(label: Text(v), selected: v == 'Split Payment' ? split : (!split && mode == v), onSelected: (_) => refresh(() { split = v == 'Split Payment'; if (!split) mode = v; }))).toList()),
        if (split) ...[
          TextField(controller: cash, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Cash amount')),
          TextField(controller: card, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Card amount')),
          TextField(controller: upi, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'UPI amount')),
        ],
      ]))),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Save bill'))],
    )));
    final payments = <String, double>{};
    if (split) {
      for (final e in {'Cash': cash, 'Card': card, 'UPI': upi}.entries) {
        final v = double.tryParse(e.value.text.trim()) ?? 0;
        if (v > 0) payments[e.key] = v;
      }
      mode = payments.keys.join(' + ');
    } else {
      payments[mode] = total;
    }
    cash.dispose(); card.dispose(); upi.dispose();
    if (accepted == null || accepted == 'cancel' || !mounted) return;
    if (order == 'Dine In' && (area.isEmpty || table.isEmpty)) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Select an area and table for Dine In.'))); return; }
    if (split &&
        ((payments.values.fold<double>(0, (a,b) => a+b) - total).abs() > 0.009 || payments.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Split payment must equal the grand total.')));
      return;
    }
    final number = (_shopDay!['nextNumber'] as num).toInt();
    if (_bills.any((b) => b.number == number.toString())) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Bill number already exists. Please check Daybook.')));
      return;
    }
    final lines = _cart.entries.map((e) {
      final item = _menuItems.firstWhere((m) => m['name'] == e.key);
      final price = (item['price'] as num).toDouble();
      return {'name': e.key, 'quantity': e.value, 'price': price, 'amount': price * e.value};
    }).toList();
    setState(() {
      _bills.insert(0, Bill(number: number.toString(), amount: total, mode: mode,
        time: DateTime.now().toIso8601String(), orderType: order, payments: payments, items: lines, area: order == 'Dine In' ? area : '', table: order == 'Dine In' ? table : '',
        customerName: _customerNameController.text.trim(), customerMobile: _customerMobileController.text.trim(),
        customerAddress: _customerAddressController.text.trim(), customerLocality: _customerLocalityController.text.trim(),
        orderNote: _orderNoteController.text.trim()));
      _selectedArea = area; _selectedTable = table;
      _shopDay!['nextNumber'] = number + 1;
      if (_activeKotId != null) _kotOrders.removeWhere((o) => o['id'] == _activeKotId);
      _cart.clear();
      _activeKotId = null;
      _discountController.text = '0';
    });
    await _save(); await _saveShopDay(); await _saveKotOrders();
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Bill $number saved successfully.')));
    if (mounted) _resetBillingForm();
    if (printKot && mounted) await _printKot(number.toString(), order, area, table, lines);
    if (accepted == 'print' && mounted) await _printCustomerBill(number.toString(), order, area, table, lines, total, mode, payments);
  }

  Widget _billSummaryRow(String label, double value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(children: [
        Expanded(child: Text(label)),
        Text('${value < 0 ? '-' : ''}₹${value.abs().toStringAsFixed(2)}'),
      ]),
    );
  }

  Future<void> _printCustomerBill(
    String number, String order, String area, String table,
    List<Map<String, dynamic>> lines, double total, String mode,
    Map<String, double> payments,
  ) async {
    final doc = pw.Document();
    final now = DateTime.now();
    doc.addPage(pw.Page(
      pageFormat: PdfPageFormat(80 * PdfPageFormat.mm, (110 + lines.length * 9).clamp(120, 500) * PdfPageFormat.mm, marginAll: 5 * PdfPageFormat.mm),
      build: (_) => pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.stretch, children: [
        pw.Center(child: pw.Text('THAALBOOK', style: pw.TextStyle(fontSize: 17, fontWeight: pw.FontWeight.bold))),
        pw.Center(child: pw.Text('CUSTOMER BILL', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold))),
        pw.Divider(),
        pw.Text('Bill No: $number'),
        pw.Text('Date: ${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}  ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}'),
        pw.Text('Order: $order'),
        if (order == 'Dine In') pw.Text('Table: $area / $table'),
        if (_customerNameController.text.trim().isNotEmpty) pw.Text('Customer: ${_customerNameController.text.trim()}'),
        if (_customerMobileController.text.trim().isNotEmpty) pw.Text('Mobile: ${_customerMobileController.text.trim()}'),
        pw.Divider(),
        for (final line in lines) pw.Padding(
          padding: const pw.EdgeInsets.symmetric(vertical: 3),
          child: pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
            pw.Expanded(child: pw.Text('${line['name']}  x${line['quantity']}')),
            pw.Text('Rs. ${(line['amount'] as num).toStringAsFixed(2)}'),
          ]),
        ),
        pw.Divider(),
        pw.Text('PAYMENT: $mode', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
        for (final entry in payments.entries) pw.Text('${entry.key}: Rs. ${entry.value.toStringAsFixed(2)}'),
        pw.Divider(),
        pw.Text('GRAND TOTAL: Rs. ${total.toStringAsFixed(2)}', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 12),
        pw.Center(child: pw.Text('Thank you!')),
      ]),
    ));
    try {
      await Printing.layoutPdf(onLayout: (_) async => doc.save());
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Bill print failed: $e')));
    }
  }

  Future<void> _showKotOptions() async {
    if (_cart.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Add at least one item before sending KOT.')));
      return;
    }
    final lines = _cart.entries.map((e) {
      final item = _menuItems.firstWhere((m) => m['name'] == e.key);
      final price = (item['price'] as num).toDouble();
      return <String, dynamic>{'name': e.key, 'quantity': e.value, 'price': price, 'amount': price * e.value};
    }).toList();
    final ticket = 'KOT-${DateTime.now().millisecondsSinceEpoch}';
    final draft = <String, dynamic>{
      'id': ticket, 'ticket': ticket, 'createdAt': DateTime.now().toIso8601String(),
      'orderType': _billingOrderType, 'area': _selectedArea, 'table': _selectedTable,
      'items': lines, 'discount': _discountController.text,
      'deliveryCharge': _deliveryChargeController.text, 'containerCharge': _containerChargeController.text,
      'tip': _tipController.text, 'customerName': _customerNameController.text,
      'customerMobile': _customerMobileController.text, 'customerAddress': _customerAddressController.text,
      'customerLocality': _customerLocalityController.text, 'orderNote': _orderNoteController.text,
    };

    // Save the pending KOT first, then print it and confirm the save.
    setState(() { _kotOrders.insert(0, draft); });
    await _saveKotOrders();
    if (!mounted) return;
    _resetBillingForm();
    await _printKot(ticket, draft['orderType'] as String,
        draft['area'] as String, draft['table'] as String, lines);
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('KOT Saved'),
        content: Text('$ticket has been saved and added to Recent Orders.'),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _resetBillingForm() {
    setState(() {
      _cart.clear(); _activeKotId = null; _billingOrderType = 'Dine In';
      _selectedTable = ''; _discountController.text = '0';
      _deliveryChargeController.text = '0'; _containerChargeController.text = '0'; _tipController.text = '0';
      _customerNameController.clear(); _customerMobileController.clear();
      _customerAddressController.clear(); _customerLocalityController.clear(); _orderNoteController.clear();
      _selectedMenuItem = ''; _billingQtyController.text = '1';
      _billingSearchController?.clear();
    });
  }

  void _openKotOrder(Map<String, dynamic> draft) {
    showDialog<void>(context: context, builder: (ctx) => AlertDialog(
      title: Text('KOT ${draft['ticket'] ?? ''}'),
      content: const Text('Choose an action for this pending kitchen order.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
        OutlinedButton(onPressed: () {
          Navigator.pop(ctx);
          setState(() {
            _cart.clear();
            for (final raw in (draft['items'] as List? ?? [])) {
              final item = Map<String, dynamic>.from(raw as Map);
              _cart[item['name'].toString()] = (item['quantity'] as num).toInt();
            }
            _activeKotId = draft['id'].toString();
            _billingOrderType = draft['orderType']?.toString() ?? 'Dine In';
            _selectedArea = draft['area']?.toString() ?? _selectedArea;
            _selectedTable = draft['table']?.toString() ?? '';
            _discountController.text = draft['discount']?.toString() ?? '0';
            _deliveryChargeController.text = draft['deliveryCharge']?.toString() ?? '0';
            _containerChargeController.text = draft['containerCharge']?.toString() ?? '0';
            _tipController.text = draft['tip']?.toString() ?? '0';
            _customerNameController.text = draft['customerName']?.toString() ?? '';
            _customerMobileController.text = draft['customerMobile']?.toString() ?? '';
            _customerAddressController.text = draft['customerAddress']?.toString() ?? '';
            _customerLocalityController.text = draft['customerLocality']?.toString() ?? '';
            _orderNoteController.text = draft['orderNote']?.toString() ?? '';
          });
        }, child: const Text('Edit Order')),
        FilledButton(onPressed: () {
          Navigator.pop(ctx);
          setState(() {
            _cart.clear();
            for (final raw in (draft['items'] as List? ?? [])) {
              final item = Map<String, dynamic>.from(raw as Map);
              _cart[item['name'].toString()] = (item['quantity'] as num).toInt();
            }
            _activeKotId = draft['id'].toString();
            _billingOrderType = draft['orderType']?.toString() ?? 'Dine In';
            _selectedArea = draft['area']?.toString() ?? _selectedArea;
            _selectedTable = draft['table']?.toString() ?? '';
            _discountController.text = draft['discount']?.toString() ?? '0';
            _deliveryChargeController.text = draft['deliveryCharge']?.toString() ?? '0';
            _containerChargeController.text = draft['containerCharge']?.toString() ?? '0';
            _tipController.text = draft['tip']?.toString() ?? '0';
            _customerNameController.text = draft['customerName']?.toString() ?? '';
            _customerMobileController.text = draft['customerMobile']?.toString() ?? '';
            _customerAddressController.text = draft['customerAddress']?.toString() ?? '';
            _customerLocalityController.text = draft['customerLocality']?.toString() ?? '';
            _orderNoteController.text = draft['orderNote']?.toString() ?? '';
          });
          _savePosBill();
        }, child: const Text('Print Bill / Payment')),
      ],
    ));
  }

  Future<void> _printKot(String ticket, String order, String area, String table, List<Map<String, dynamic>> lines) async {
    final now = DateTime.now();
    final doc = pw.Document();
    final note = _orderNoteController.text.trim();
    final customer = _customerNameController.text.trim();
    final mobile = _customerMobileController.text.trim();
    final address = _customerAddressController.text.trim();
    final locality = _customerLocalityController.text.trim();
    final noteLines = note.isEmpty ? 0 : (note.length / 30).ceil();
    final paperHeight = (85 + lines.length * 10 + noteLines * 5).clamp(100, 450).toDouble() * PdfPageFormat.mm;
    doc.addPage(pw.Page(
      pageFormat: PdfPageFormat(80 * PdfPageFormat.mm, paperHeight, marginAll: 5 * PdfPageFormat.mm),
      build: (_) => pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.stretch, children: [
        pw.Center(child: pw.Text('THAALBOOK', style: pw.TextStyle(fontSize: 17, fontWeight: pw.FontWeight.bold))),
        pw.Center(child: pw.Text('KITCHEN ORDER TICKET', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold))),
        pw.Divider(thickness: 1.5),
        pw.Text('KOT / ORDER: $ticket', style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold)),
        pw.Text('Date: ${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}  ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}', style: const pw.TextStyle(fontSize: 9)),
        pw.SizedBox(height: 5),
        pw.Text('TYPE: ${order.toUpperCase()}', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
        if (order == 'Dine In') pw.Text('TABLE: $area / $table', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
        if (customer.isNotEmpty) pw.Text('CUSTOMER: $customer', style: const pw.TextStyle(fontSize: 10)),
        if (mobile.isNotEmpty) pw.Text('MOBILE: $mobile', style: const pw.TextStyle(fontSize: 10)),
        if (address.isNotEmpty || locality.isNotEmpty) pw.Text('ADDRESS: ${[address, locality].where((v) => v.isNotEmpty).join(', ')}', style: const pw.TextStyle(fontSize: 9)),
        pw.Divider(),
        pw.Text('ITEM / QTY', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10)),
        pw.Divider(),
        for (final item in lines)
          pw.Padding(
            padding: const pw.EdgeInsets.symmetric(vertical: 4),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(item['name'].toString(), style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
                pw.SizedBox(height: 2),
                pw.Text('QTY: ' + item['quantity'].toString(), style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold)),
              ],
            ),
          ),
        if (note.isNotEmpty) ...[pw.Divider(), pw.Text('ORDER NOTE:', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)), pw.Text(note, style: const pw.TextStyle(fontSize: 10))],
        pw.Divider(thickness: 1.5),
        pw.Center(child: pw.Text('--- KITCHEN COPY ---', style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold))),
      ]),
    ));
    try {
      await Printing.layoutPdf(onLayout: (_) async => doc.save(), name: 'KOT_$ticket');
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('KOT printing failed: $e')));
    }
  }

  Widget _billingPage() {
    final recent = _bills.where(_isToday).take(30).toList();
    final pendingKots = _kotOrders.toList();
    final area = _tableAreas.where((a) => a['name'] == _selectedArea).firstOrNull;
    final tables = area == null ? <String>[] : (area['tables'] as List).map((e) => e.toString()).toList();
    final subtotal = _cart.entries.fold<double>(0, (sum, e) {
      final item = _menuItems.firstWhere((m) => m['name'] == e.key);
      return sum + (item['price'] as num).toDouble() * e.value;
    });
    final taxTotal = _cart.entries.fold<double>(0, (sum, e) {
      final item = _menuItems.firstWhere((m) => m['name'] == e.key);
      final rate = (item['tax'] as num?)?.toDouble() ?? 0;
      return sum + (item['price'] as num).toDouble() * e.value * rate / 100;
    });
    final discount = double.tryParse(_discountController.text) ?? 0;
    final delivery = _billingOrderType == 'Delivery' ? (double.tryParse(_deliveryChargeController.text) ?? 0) : 0;
    final container = double.tryParse(_containerChargeController.text) ?? 0;
    final tip = double.tryParse(_tipController.text) ?? 0;
    final grand = (subtotal + taxTotal - discount + delivery + container + tip).clamp(0, double.infinity).toDouble();
    Widget field(TextEditingController c, String label, {double width = 180, TextInputType? keyboard}) =>
      SizedBox(width: width, child: TextField(controller: c, keyboardType: keyboard,
        decoration: InputDecoration(labelText: label, border: const OutlineInputBorder(), isDense: true),
        onChanged: (_) => setState(() {})));
    Widget charge(TextEditingController c, String label) => field(c, label, width: 150, keyboard: const TextInputType.numberWithOptions(decimal: true));
    Widget totalLine(String label, double amount, {bool strong = false}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 5), child: Row(mainAxisAlignment: MainAxisAlignment.end, children: [
        Text(label, style: TextStyle(fontWeight: strong ? FontWeight.w800 : FontWeight.normal)),
        const SizedBox(width: 18), SizedBox(width: 105, child: Text('₹${amount.toStringAsFixed(2)}',
          textAlign: TextAlign.right, style: TextStyle(fontWeight: strong ? FontWeight.w800 : FontWeight.normal))),
      ]));
    return Padding(padding: const EdgeInsets.all(12), child: Column(children: [
      Row(children: [
        const Expanded(child: Text('UNIVERSAL BILLING', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800))),
        IconButton(tooltip: 'Refresh orders', onPressed: () => setState(() {}), icon: const Icon(Icons.refresh)),
        FilledButton.icon(onPressed: _manageTableAreas, icon: const Icon(Icons.add), label: const Text('Add Table / Area')),
        const SizedBox(width: 8),
        FilledButton.icon(onPressed: _addMenuItem, icon: const Icon(Icons.add_shopping_cart), label: const Text('Add Menu Item')),
      ]),
      const SizedBox(height: 10),
      Expanded(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SizedBox(width: 220, child: Card(margin: EdgeInsets.zero, child: Column(children: [
          const Padding(padding: EdgeInsets.all(12), child: Row(children: [Icon(Icons.receipt_long), SizedBox(width: 8), Text('RECENT ORDERS', style: TextStyle(fontWeight: FontWeight.w800))])),
          const Divider(height: 1),
          Expanded(child: pendingKots.isEmpty && recent.isEmpty ? const Center(child: Text('No orders yet')) : ListView(children: [
            if (pendingKots.isNotEmpty) ...[
              const Padding(padding: EdgeInsets.all(8), child: Text('PENDING KOT', style: TextStyle(color: Colors.orangeAccent, fontWeight: FontWeight.w800))),
              for (final kot in pendingKots) ListTile(dense: true, leading: const Icon(Icons.soup_kitchen, color: Colors.orangeAccent),
                title: Text(kot['ticket']?.toString() ?? 'KOT'),
                subtitle: Text(kot['orderType'] == 'Dine In' ? '${kot['area']} • ${kot['table']}' : kot['orderType']?.toString() ?? ''),
                trailing: const Icon(Icons.chevron_right), onTap: () => _openKotOrder(kot)),
              const Divider(),
            ],
            if (recent.isNotEmpty) const Padding(padding: EdgeInsets.all(8), child: Text('COMPLETED BILLS', style: TextStyle(fontWeight: FontWeight.w800))),
            for (final bill in recent) ListTile(dense: true, title: Text('#${bill.number}'),
              subtitle: Text(bill.orderType == 'Dine In' ? '${bill.area} • ${bill.table}' : bill.orderType),
              trailing: Text('₹${bill.amount.toStringAsFixed(0)}'), onTap: () => _editBill(bill)),
          ])),
        ]))),
        const SizedBox(width: 10),
        Expanded(child: Card(margin: EdgeInsets.zero, child: Padding(padding: const EdgeInsets.all(14), child: ListView(children: [
          Wrap(spacing: 10, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
            for (final type in const ['Delivery', 'Pickup', 'Dine In'])
              ChoiceChip(label: Text(type), selected: _billingOrderType == type,
                onSelected: (_) => setState(() { _billingOrderType = type; })),
            if (_billingOrderType == 'Dine In') ...[
              SizedBox(width: 135, child: DropdownButtonFormField<String>(
                value: _tableAreas.any((a) => a['name'] == _selectedArea) ? _selectedArea : null,
                decoration: const InputDecoration(labelText: 'Area', isDense: true, border: OutlineInputBorder()),
                items: _tableAreas.map((a) => DropdownMenuItem(value: a['name'].toString(), child: Text(a['name'].toString()))).toList(),
                onChanged: (v) => setState(() { _selectedArea = v ?? ''; _selectedTable = ''; }))),
              SizedBox(width: 120, child: DropdownButtonFormField<String>(
                value: tables.contains(_selectedTable) ? _selectedTable : null,
                decoration: const InputDecoration(labelText: 'Table No.', isDense: true, border: OutlineInputBorder()),
                items: tables.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                onChanged: (v) => setState(() => _selectedTable = v ?? ''))),
            ],
            SizedBox(width: 180, child: TextField(decoration: const InputDecoration(labelText: 'Assign to', isDense: true, border: OutlineInputBorder()))),
            SizedBox(width: 90, child: TextField(keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Persons', hintText: '1', isDense: true, border: OutlineInputBorder()))),
            Text('Next Bill: ${_shopDay?['nextNumber'] ?? '—'}', style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF8DDCCB))),
          ]),
          const SizedBox(height: 12),
          Wrap(spacing: 10, runSpacing: 10, children: [
            field(_customerMobileController, 'Mobile', keyboard: TextInputType.phone),
            field(_customerNameController, 'Customer Name', width: 210),
            if (_billingOrderType == 'Delivery') ...[
              field(_customerAddressController, 'Delivery Address', width: 250),
              field(_customerLocalityController, 'Locality', width: 180),
            ],
          ]),
          const SizedBox(height: 12),
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Expanded(flex: 6, child: Autocomplete<String>(
              initialValue: TextEditingValue(text: _selectedMenuItem),
              optionsBuilder: (value) {
                final query = value.text.trim().toLowerCase();
                return _menuItems.where((m) {
                  final available = (m['orderTypes'] as List?)?.contains(_billingOrderType) ?? true;
                  final name = m['name'].toString().toLowerCase();
                  final shortCode = (m['shortCode'] ?? '').toString().toLowerCase();
                  final shortCode2 = (m['shortCode2'] ?? '').toString().toLowerCase();
                  return available && (query.isEmpty || name.contains(query) ||
                    shortCode.contains(query) || shortCode2.contains(query));
                }).map((m) => m['name'].toString());
              },
              displayStringForOption: (option) => option,
              onSelected: (value) {
                setState(() => _selectedMenuItem = value);
                _billingQtyController.selection = TextSelection(
                  baseOffset: 0, extentOffset: _billingQtyController.text.length);
                _billingQtyFocusNode.requestFocus();
              },
              fieldViewBuilder: (context, controller, focusNode, onSubmitted) {
                _billingSearchController = controller;
                _billingSearchFocusNode = focusNode;
                return Focus(
                  onKeyEvent: (node, event) {
                    if (event is KeyDownEvent && event.logicalKey == LogicalKeyboardKey.enter &&
                        HardwareKeyboard.instance.isControlPressed && controller.text.trim().isEmpty) {
                      _showKotOptions();
                      return KeyEventResult.handled;
                    }
                    return KeyEventResult.ignored;
                  },
                  child: TextField(
                  controller: controller,
                  focusNode: focusNode,
                  textInputAction: TextInputAction.search,
                  decoration: const InputDecoration(
                    labelText: 'Search / Select Item',
                    hintText: 'Type item name or short code',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  onChanged: (value) {
                    if (_selectedMenuItem.isNotEmpty) {
                      setState(() => _selectedMenuItem = '');
                    }
                  },
                  onSubmitted: (_) => onSubmitted(),
                ));
              },
              optionsViewBuilder: (context, onSelected, options) => Align(
                alignment: Alignment.topLeft,
                child: Material(
                  elevation: 8,
                  borderRadius: BorderRadius.circular(10),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 300, maxWidth: 700),
                    child: ListView.builder(
                      padding: EdgeInsets.zero,
                      shrinkWrap: true,
                      itemCount: options.length,
                      itemBuilder: (context, index) {
                        final highlightedIndex = AutocompleteHighlightedOption.of(context);
                        final isHighlighted = highlightedIndex == index;
                        final name = options.elementAt(index);
                        final item = _menuItems.firstWhere((m) => m['name'] == name);
                        final code = (item['shortCode'] ?? '').toString();
                        final code2 = (item['shortCode2'] ?? '').toString();
                        return ListTile(
                          dense: true,
                          selected: isHighlighted,
                          selectedTileColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.18),
                          title: Text(name),
                          subtitle: code.isEmpty && code2.isEmpty
                            ? null
                            : Text([if (code.isNotEmpty) code, if (code2.isNotEmpty) code2].join(' • ')),
                          trailing: Text('₹${(item['price'] as num).toStringAsFixed(2)}'),
                          onTap: () => onSelected(name),
                        );
                      },
                    ),
                  ),
                ),
              ),
            )),
            const SizedBox(width: 8),
            SizedBox(width: 105, child: TextField(
              controller: _billingQtyController,
              focusNode: _billingQtyFocusNode,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(labelText: 'Qty', border: OutlineInputBorder(), isDense: true),
              onSubmitted: (_) {
                final qty = int.tryParse(_billingQtyController.text.trim()) ?? 0;
                if (_selectedMenuItem.isEmpty || qty < 1) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Select an item and enter a valid quantity.')));
                  return;
                }
                setState(() {
                  _cart[_selectedMenuItem] = (_cart[_selectedMenuItem] ?? 0) + qty;
                  _selectedMenuItem = '';
                  _billingQtyController.text = '1';
                  _billingSearchController?.clear();
                });
                _billingSearchFocusNode?.requestFocus();
              },
            )),
            const SizedBox(width: 8),
            FilledButton.icon(
              onPressed: _selectedMenuItem.isEmpty ? null : () {
                final qty = int.tryParse(_billingQtyController.text.trim()) ?? 0;
                if (qty < 1) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter a valid quantity.')));
                  return;
                }
                setState(() {
                  _cart[_selectedMenuItem] = (_cart[_selectedMenuItem] ?? 0) + qty;
                  _selectedMenuItem = '';
                  _billingQtyController.text = '1';
                  _billingSearchController?.clear();
                });
                _billingSearchFocusNode?.requestFocus();
              },
              icon: const Icon(Icons.add),
              label: const Text('Add Item'),
            ),
          ]),
          const SizedBox(height: 10),
          Container(color: const Color(0xFF9F2437), padding: const EdgeInsets.all(10), child: const Row(children: [
            Expanded(flex: 4, child: Text('ITEM', style: TextStyle(fontWeight: FontWeight.w800))),
            Expanded(flex: 2, child: Text('SPECIAL NOTE', style: TextStyle(fontWeight: FontWeight.w800))),
            Expanded(child: Text('QTY', style: TextStyle(fontWeight: FontWeight.w800))),
            Expanded(child: Text('PRICE', style: TextStyle(fontWeight: FontWeight.w800))),
            Expanded(child: Text('AMOUNT', style: TextStyle(fontWeight: FontWeight.w800))),
          ])),
          if (_cart.isEmpty) const SizedBox(height: 70, child: Center(child: Text('Add menu items to start billing.'))),
          for (final e in _cart.entries) Builder(builder: (context) {
            final item = _menuItems.firstWhere((m) => m['name'] == e.key);
            final price = (item['price'] as num).toDouble();
            final rate = (item['tax'] as num?)?.toDouble() ?? 0;
            return Container(padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
              decoration: BoxDecoration(border: Border(bottom: BorderSide(color: Theme.of(context).dividerColor))),
              child: Row(children: [
                Expanded(flex: 4, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(e.key, style: const TextStyle(fontWeight: FontWeight.w600)),
                  if (rate > 0) Text('Tax: ${rate.toStringAsFixed(2)}%', style: const TextStyle(fontSize: 11, color: Colors.white60)),
                ])),
                const Expanded(flex: 2, child: Text('—')),
                Expanded(child: Row(children: [
                  IconButton(visualDensity: VisualDensity.compact, onPressed: () => setState(() { if (e.value <= 1) { _cart.remove(e.key); } else { _cart[e.key] = e.value - 1; } }), icon: const Icon(Icons.remove_circle_outline)),
                  Text('${e.value}'),
                  IconButton(visualDensity: VisualDensity.compact, onPressed: () => setState(() => _cart[e.key] = e.value + 1), icon: const Icon(Icons.add_circle_outline)),
                ])),
                Expanded(child: Text('₹${price.toStringAsFixed(2)}')),
                Expanded(child: Text('₹${(price * e.value).toStringAsFixed(2)}')),
              ]));
          }),
          const SizedBox(height: 6),
          totalLine('Total Qty.', _cart.values.fold<int>(0, (a, b) => a + b).toDouble()),
          totalLine('Sub Total', subtotal),
          if (taxTotal > 0) totalLine('Applied Taxes', taxTotal),
          Wrap(spacing: 8, runSpacing: 8, children: [
            if (_billingOrderType == 'Delivery') charge(_deliveryChargeController, 'Delivery Charge'),
            charge(_containerChargeController, 'Container Charge'),
            charge(_discountController, 'Discount'),
          ]),
          const SizedBox(height: 8),
          TextField(controller: _orderNoteController, decoration: const InputDecoration(labelText: 'Order Notes', border: OutlineInputBorder(), isDense: true)),
          const SizedBox(height: 8),
          totalLine('Tip', tip),
          Row(mainAxisAlignment: MainAxisAlignment.end, children: [
            const Text('Grand Total (₹)', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 17)),
            const SizedBox(width: 18),
            Text('₹${grand.toStringAsFixed(2)}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF55C878))),
          ]),
          const SizedBox(height: 10),
          SizedBox(width: double.infinity, child: FilledButton.icon(
            onPressed: _cart.isEmpty || _shopDay == null || _shopDay!['endAt'] != null ||
              (_billingOrderType == 'Dine In' && (_selectedArea.isEmpty || _selectedTable.isEmpty)) ||
              discount < 0 || discount > subtotal || grand <= 0 ? null : _savePosBill,
            icon: const Icon(Icons.save), label: const Text('SAVE BILL & PAYMENT'))),
        ])))),
      ])),
    ]));
  }

  DateTime? _billDateTime(Bill bill) {
    final direct = DateTime.tryParse(bill.time);
    if (direct != null) return direct;
    final match = RegExp(r'^(\d{4}-\d{2}-\d{2})\s+(\d{1,2}):(\d{2})\s*(AM|PM)$', caseSensitive: false).firstMatch(bill.time.trim());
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
    final start = DateTime(_dashboardFromDate.year, _dashboardFromDate.month, _dashboardFromDate.day,
      _dashboardFromTime.hour, _dashboardFromTime.minute);
    final end = DateTime(_dashboardToDate.year, _dashboardToDate.month, _dashboardToDate.day,
      _dashboardToTime.hour, _dashboardToTime.minute);
    final selected = _bills.where((b) {
      final dt = _billDateTime(b);
      return dt != null && !dt.isBefore(start) && !dt.isAfter(end);
    }).toList();
    final total = selected.fold<double>(0, (sum, b) => sum + b.amount);
    double paymentTotal(String mode) => selected.fold<double>(0, (sum, b) =>
      sum + (b.payments.isEmpty
        ? (b.mode.toLowerCase() == mode.toLowerCase() ? b.amount : 0)
        : (b.payments[mode] ?? 0)));
    double orderTotal(String order) => selected.where((b) => b.orderType == order)
      .fold<double>(0, (sum, b) => sum + b.amount);
    Future<void> pickDate(bool from) async {
      final d = await showDatePicker(context: context,
        initialDate: from ? _dashboardFromDate : _dashboardToDate,
        firstDate: DateTime(2020), lastDate: DateTime(2100));
      if (d != null && mounted) setState(() {
        if (from) { _dashboardFromDate = d; } else { _dashboardToDate = d; }
      });
    }
    Future<void> pickTime(bool from) async {
      final t = await showTimePicker(context: context,
        initialTime: from ? _dashboardFromTime : _dashboardToTime);
      if (t != null && mounted) setState(() {
        if (from) { _dashboardFromTime = t; } else { _dashboardToTime = t; }
      });
    }
    String dateLabel(DateTime d) => '${d.day.toString().padLeft(2,'0')}/${d.month.toString().padLeft(2,'0')}/${d.year}';
    return ListView(padding: const EdgeInsets.all(20), children: [
      Text('Dashboard', style: Theme.of(context).textTheme.headlineSmall),
      const SizedBox(height: 14),
      Card(child: Padding(padding: const EdgeInsets.all(14), child: Column(
        crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('SALES PERIOD', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 0.6)),
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 8, children: [
            OutlinedButton.icon(onPressed: () => pickDate(true), icon: const Icon(Icons.calendar_month),
              label: Text('From: ${dateLabel(_dashboardFromDate)}')),
            OutlinedButton.icon(onPressed: () => pickTime(true), icon: const Icon(Icons.schedule),
              label: Text(_dashboardFromTime.format(context))),
          ]),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: [
            OutlinedButton.icon(onPressed: () => pickDate(false), icon: const Icon(Icons.calendar_month),
              label: Text('To: ${dateLabel(_dashboardToDate)}')),
            OutlinedButton.icon(onPressed: () => pickTime(false), icon: const Icon(Icons.schedule),
              label: Text(_dashboardToTime.format(context))),
          ]),
          if (end.isBefore(start))
            const Padding(padding: EdgeInsets.only(top: 8),
              child: Text('To date/time must be after From date/time', style: TextStyle(color: Colors.redAccent))),
        ],
      ))),
      const SizedBox(height: 16),
      if (!end.isBefore(start))
        Wrap(spacing: 12, runSpacing: 12, children: [
          _metric('Total Sales',total,Colors.green),
          _metric('Cash',paymentTotal('Cash'),Colors.green),
          _metric('UPI',paymentTotal('UPI'),Colors.teal),
          _metric('Card',paymentTotal('Card'),Colors.blue),
          _metric('Swiggy',orderTotal('Swiggy'),Colors.deepOrange),
          _metric('Zomato',orderTotal('Zomato'),Colors.red),
          _metric('Toing',orderTotal('Toing'),Colors.lightGreen),
          _countMetric('Total Bills',selected.length,Colors.amber),
        ])
      else
        const Padding(padding: EdgeInsets.all(16), child: Text('Please select a valid date and time range.')),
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
        leading: CircleAvatar(backgroundColor: switch (b.orderType) {
           'On Store' => const Color(0xFF073A3A),
           'Swiggy' => const Color(0xFF403000),
           'Zomato' => const Color(0xFF420F16),
           'Toing' => const Color(0xFF10351C),
           _ => const Color(0xFF202020),
         }, child: Icon(Icons.receipt_long, color: _orderTypeColor(b.orderType))),
        title: Text('Bill ${b.number}  •  ₹${b.amount.toStringAsFixed(2)}'),
        subtitle: Text('${_billDateTime(b) == null ? b.time : TimeOfDay.fromDateTime(_billDateTime(b)!).format(context)}  •  ${b.orderType}  •  ${_billPaymentLabel(b)}\\n${b.items.isEmpty ? 'Bill Entry' : b.items.map((i) => '${i['name']} × ${i['quantity']}').join(', ')}'),
        isThreeLine: true,
      ))),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ThaalBook'), actions:[IconButton(tooltip:'Daily closing', icon:const Icon(Icons.summarize_outlined), onPressed:_closing)]),
      body: _loading ? const Center(child:CircularProgressIndicator()) : Row(children: [
        NavigationRail(selectedIndex: _selectedIndex, onDestinationSelected: (i) => setState(() => _selectedIndex = i), labelType: NavigationRailLabelType.all, backgroundColor: const Color(0xFF050505), destinations: const [
          NavigationRailDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard), label: Text('Dashboard')),
          NavigationRailDestination(icon: Icon(Icons.receipt_long_outlined), selectedIcon: Icon(Icons.receipt_long), label: Text('Daybook')),
          NavigationRailDestination(icon: Icon(Icons.point_of_sale_outlined), selectedIcon: Icon(Icons.point_of_sale), label: Text('Billing')),
          NavigationRailDestination(icon: Icon(Icons.assessment_outlined), selectedIcon: Icon(Icons.assessment), label: Text('Reports')),
          NavigationRailDestination(icon: Icon(Icons.calculate_outlined), selectedIcon: Icon(Icons.calculate), label: Text('Closing Sheet')),
        ]),
        const VerticalDivider(width: 1),
        Expanded(
          child: IndexedStack(
            index: _selectedIndex,
            children: [
              _dashboardPage(),
              _daybookPage(),
              _billingPage(),
              _reportsPage(),
              const ClosingSheetPage(),
            ],
          ),
        ),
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

    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: const Color(0xFF101010),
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
        fillColor:const Color(0xFF111111),prefixText:text?null:'₹ ',
        contentPadding:const EdgeInsets.symmetric(horizontal:12,vertical:16))),
  );

  Widget _result(String label,double amount,{bool highlight=false})=>Container(
    width:double.infinity,height:68,padding:const EdgeInsets.symmetric(horizontal:13,vertical:9),
    alignment:Alignment.centerLeft,
    decoration:BoxDecoration(color:highlight?const Color(0xFF171717):const Color(0xFF101010),
      borderRadius:BorderRadius.circular(12),border:Border.all(color:const Color(0xFF333333))),
    child:Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisAlignment:MainAxisAlignment.center,
      children:[Text(label,maxLines:1,overflow:TextOverflow.ellipsis,
        style:const TextStyle(color:Color(0xFFAAAAAA),fontSize:11)),const SizedBox(height:3),
        Text(money(amount),maxLines:1,overflow:TextOverflow.ellipsis,
          style:TextStyle(fontSize:highlight?16:14,fontWeight:FontWeight.w700,color:const Color(0xFFE7F0EC)))]),
  );

  Widget _section(String title,List<Widget> children)=>Card(
    margin:const EdgeInsets.only(bottom:10),
    child:Padding(padding:const EdgeInsets.all(14),
      child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text(title,style:const TextStyle(fontSize:15,fontWeight:FontWeight.w700,color:Color(0xFFF5F5F5))),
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
      backgroundColor: const Color(0xFF101010),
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
                backgroundColor: const Color(0xFF101010),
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
  Future<void> _reset() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF101010),
        title: const Text('Reset Closing Sheet?'),
        content: Text('All entered values for $_dateKey will be cleared. Closing History will not be deleted.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    setState(() => _loading = true);
    for (final c in _fields) { c.clear(); }
    _branch.text = 'HMT KLAMASSERY';
    _opening.text = '2000';
    await _save();
    if (mounted) setState(() => _loading = false);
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
          const Text('Daily Sales & Cash Closing',style:TextStyle(fontSize:22,fontWeight:FontWeight.w700,color:Color(0xFFF5F5F5))),
          Wrap(spacing:8,runSpacing:8,children:[
            OutlinedButton.icon(onPressed:_pickDate,icon:const Icon(Icons.calendar_month),label:Text(_dateKey)),
            OutlinedButton.icon(onPressed:_showHistory,icon:const Icon(Icons.history),label:const Text('History')),
            OutlinedButton.icon(onPressed:_reset,icon:const Icon(Icons.restart_alt),label:const Text('Reset'),style:OutlinedButton.styleFrom(foregroundColor:Colors.redAccent)),
            FilledButton.icon(focusNode:_pdfFocus,onPressed:_pdf,icon:const Icon(Icons.picture_as_pdf),label:const Text('Save PDF')),
          ]),
        ]),
      const Padding(padding:EdgeInsets.only(top:4,bottom:10),
        child:Text('* Manual entry required  •  Calculated fields update automatically',style:TextStyle(fontSize:12,color:Color(0xFFAAAAAA)))),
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
