import 'package:flutter/material.dart';

import '../models/pos_order_item.dart';

class PosOrderCart extends StatelessWidget {
  const PosOrderCart({
    super.key,
    required this.items,
    required this.onChanged,
    required this.onClear,
  });

  final List<PosOrderItem> items;
  final ValueChanged<List<PosOrderItem>> onChanged;
  final VoidCallback onClear;

  double get subtotal => items.fold(
        0,
        (total, item) => total + item.unitPrice * item.quantity,
      );

  double get gst => items.fold(
        0,
        (total, item) =>
            total + item.unitPrice * item.quantity * item.gstPercent / 100,
      );

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Current order',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            TextButton.icon(
              onPressed: items.isEmpty ? null : onClear,
              icon: const Icon(Icons.delete_outline),
              label: const Text('Clear'),
            ),
          ],
        ),
        Expanded(
          child: ListView(
            children: [
              for (var index = 0; index < items.length; index++)
                _CartLine(
                  item: items[index],
                  onChanged: (updated) {
                    final next = [...items];
                    if (updated == null) {
                      next.removeAt(index);
                    } else {
                      next[index] = updated;
                    }
                    onChanged(next);
                  },
                ),
            ],
          ),
        ),
        const Divider(),
        _amountRow('Subtotal', subtotal),
        _amountRow('GST', gst),
        _amountRow('Total', subtotal + gst),
      ],
    );
  }

  Widget _amountRow(String label, double amount) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label),
            Text('Rs. ${amount.toStringAsFixed(2)}'),
          ],
        ),
      );
}

class _CartLine extends StatefulWidget {
  const _CartLine({required this.item, required this.onChanged});

  final PosOrderItem item;
  final ValueChanged<PosOrderItem?> onChanged;

  @override
  State<_CartLine> createState() => _CartLineState();
}

class _CartLineState extends State<_CartLine> {
  late final TextEditingController noteController;

  @override
  void initState() {
    super.initState();
    noteController = TextEditingController(text: widget.item.specialNote);
  }

  @override
  void dispose() {
    noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(item.itemName),
            Row(
              children: [
                IconButton(
                  onPressed: () {
                    if (item.quantity == 1) {
                      widget.onChanged(null);
                    } else {
                      widget.onChanged(_copy(item, quantity: item.quantity - 1));
                    }
                  },
                  icon: const Icon(Icons.remove_circle_outline),
                ),
                Text('${item.quantity}'),
                IconButton(
                  onPressed: () =>
                      widget.onChanged(_copy(item, quantity: item.quantity + 1)),
                  icon: const Icon(Icons.add_circle_outline),
                ),
                const Spacer(),
                Text(
                  'Rs. ${(item.unitPrice * item.quantity).toStringAsFixed(2)}',
                ),
              ],
            ),
            TextField(
              controller: noteController,
              decoration: const InputDecoration(
                isDense: true,
                labelText: 'Kitchen note',
              ),
              onSubmitted: (value) =>
                  widget.onChanged(_copy(item, note: value)),
            ),
          ],
        ),
      ),
    );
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
}
