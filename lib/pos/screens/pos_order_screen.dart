import 'package:flutter/material.dart';

import '../models/pos_category.dart';
import '../models/pos_menu_item.dart';
import '../models/pos_order.dart';
import '../models/pos_order_item.dart';
import '../models/pos_table.dart';
import '../repositories/pos_category_repository.dart';
import '../repositories/pos_menu_repository.dart';
import '../repositories/pos_order_repository.dart';
import '../repositories/pos_table_repository.dart';
import '../services/pos_kot_print_service.dart';
import '../services/pos_kot_service.dart';
import '../widgets/pos_order_cart.dart';

class PosOrderScreen extends StatefulWidget {
  const PosOrderScreen({
    super.key,
    required this.categoryRepository,
    required this.menuRepository,
    required this.orderRepository,
    required this.tableRepository,
    required this.kotService,
    required this.kotPrintService,
  });

  final PosCategoryRepository categoryRepository;
  final PosMenuRepository menuRepository;
  final PosOrderRepository orderRepository;
  final PosTableRepository tableRepository;
  final PosKotService kotService;
  final PosKotPrintService kotPrintService;

  @override
  State<PosOrderScreen> createState() => _PosOrderScreenState();
}

class _PosOrderScreenState extends State<PosOrderScreen> {
  PosOrderType orderType = PosOrderType.takeaway;
  String? tableId;
  String? categoryId;
  String search = '';
  PosOrder? order;
  List<PosOrderItem> cart = [];
  bool busy = false;

  List<PosCategory> get categories =>
      widget.categoryRepository.getAll().where((c) => c.isActive).toList();

  List<PosMenuItem> get menu => widget.menuRepository.available.where((item) {
        final matchesCategory =
            categoryId == null || item.categoryId == categoryId;
        return matchesCategory &&
            item.name.toLowerCase().contains(search.toLowerCase());
      }).toList();

  void _addItem(PosMenuItem item) {
    final index = cart.indexWhere(
      (line) => line.menuItemId == item.id && line.variantId == null,
    );
    setState(() {
      if (index >= 0) {
        cart[index] = _copy(cart[index], quantity: cart[index].quantity + 1);
      } else {
        cart = [
          ...cart,
          PosOrderItem(
            menuItemId: item.id,
            itemName: item.name,
            unitPrice: item.basePrice,
            gstPercent: item.gstPercent,
            quantity: 1,
          ),
        ];
      }
    });
  }

  PosOrderItem _copy(
    PosOrderItem item, {
    int? quantity,
    String? note,
  }) =>
      PosOrderItem(
        menuItemId: item.menuItemId,
        itemName: item.itemName,
        variantId: item.variantId,
        variantName: item.variantName,
        unitPrice: item.unitPrice,
        gstPercent: item.gstPercent,
        quantity: quantity ?? item.quantity,
        discountAmount: item.discountAmount,
        specialNote: note ?? item.specialNote,
      );

  Future<PosOrder> _ensureOrder() async {
    if (order != null) return order!;
    if (orderType == PosOrderType.dineIn && tableId == null) {
      throw StateError('Select an available table for dine-in.');
    }
    final created = await widget.orderRepository.openOrder(
      orderNumber: DateTime.now().millisecondsSinceEpoch.toString(),
      orderType: orderType,
      tableId: orderType == PosOrderType.dineIn ? tableId : null,
    );
    order = created;
    return created;
  }

  Future<void> _save({required bool sendKot}) async {
    if (cart.isEmpty) {
      _message('Add at least one item.');
      return;
    }
    setState(() => busy = true);
    try {
      final current = await _ensureOrder();
      final saved = await widget.orderRepository.updateItems(current.id, cart);
      order = saved;
      if (sendKot) {
        final existing = widget.kotService.forOrder(saved.id);
        final kot = existing.isEmpty
            ? await widget.kotService.createInitialKot(saved)
            : await widget.kotService.createDeltaKot(saved);
        if (kot != null) {
          await widget.kotPrintService.printKot(
            kot: kot,
            order: saved,
            width: PosThermalWidth.mm80,
            table: _selectedTable,
          );
        } else {
          _message('No new items to send to kitchen.');
        }
      } else {
        _message('Order saved.');
      }
    } catch (error) {
      _message('$error');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  PosTable? get _selectedTable {
    final selectedId = order?.tableId ?? tableId;
    if (selectedId == null) return null;
    for (final table in widget.tableRepository.getAll()) {
      if (table.id == selectedId) return table;
    }
    return null;
  }

  Future<void> _cancel() async {
    if (order != null) {
      await widget.orderRepository.cancel(order!.id);
    }
    if (!mounted) return;
    setState(() {
      order = null;
      cart = [];
      tableId = null;
    });
  }

  void _message(String value) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(value)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final availableTables = widget.tableRepository
        .getAll()
        .where((table) => table.status == PosTableStatus.available)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('POS Billing'),
        actions: [
          DropdownButton<PosOrderType>(
            value: orderType,
            onChanged: order == null
                ? (value) {
                    if (value != null) setState(() => orderType = value);
                  }
                : null,
            items: PosOrderType.values
                .map(
                  (type) => DropdownMenuItem(
                    value: type,
                    child: Text(type.name.toUpperCase()),
                  ),
                )
                .toList(),
          ),
          if (orderType == PosOrderType.dineIn && order == null)
            DropdownButton<String>(
              hint: const Text('Table'),
              value: tableId,
              onChanged: (value) => setState(() => tableId = value),
              items: availableTables
                  .map(
                    (table) => DropdownMenuItem(
                      value: table.id,
                      child: Text(table.name),
                    ),
                  )
                  .toList(),
            ),
          const SizedBox(width: 12),
        ],
      ),
      body: Row(
        children: [
          Expanded(
            flex: 3,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  TextField(
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.search),
                      labelText: 'Search menu',
                    ),
                    onChanged: (value) => setState(() => search = value),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 48,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        _categoryChip(null, 'All'),
                        for (final category in categories)
                          _categoryChip(category.id, category.name),
                      ],
                    ),
                  ),
                  Expanded(
                    child: GridView.builder(
                      gridDelegate:
                          const SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: 170,
                        mainAxisExtent: 105,
                      ),
                      itemCount: menu.length,
                      itemBuilder: (context, index) {
                        final item = menu[index];
                        return Card(
                          child: InkWell(
                            onTap: () => _addItem(item),
                            child: Padding(
                              padding: const EdgeInsets.all(8),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.name,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const Spacer(),
                                  Text(
                                    'Rs. ${item.basePrice.toStringAsFixed(2)}',
                                  ),
                                  Text(
                                    item.isOutOfStock
                                        ? 'Out of stock'
                                        : 'Available',
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          const VerticalDivider(width: 1),
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  Expanded(
                    child: PosOrderCart(
                      items: cart,
                      onChanged: (value) => setState(() => cart = value),
                      onClear: () => setState(() => cart = []),
                    ),
                  ),
                  if (order != null)
                    Text('Running: ${order!.orderNumber}'),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: busy ? null : () => _save(sendKot: false),
                          child: const Text('Save'),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: FilledButton(
                          onPressed: busy ? null : () => _save(sendKot: true),
                          child: const Text('Save & KOT'),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: TextButton(
                          onPressed: busy ? null : _cancel,
                          child: const Text('Cancel'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _categoryChip(String? id, String label) => Padding(
        padding: const EdgeInsets.only(right: 6),
        child: ChoiceChip(
          label: Text(label),
          selected: categoryId == id,
          onSelected: (_) => setState(() => categoryId = id),
        ),
      );
}
