import 'package:flutter_test/flutter_test.dart';
import 'package:thaal_book/pos/models/pos_category.dart';
import 'package:thaal_book/pos/models/pos_daybook_sync.dart';
import 'package:thaal_book/pos/models/pos_kot.dart';
import 'package:thaal_book/pos/models/pos_menu_item.dart';
import 'package:thaal_book/pos/models/pos_order.dart';
import 'package:thaal_book/pos/models/pos_order_item.dart';
import 'package:thaal_book/pos/models/pos_table.dart';
import 'package:thaal_book/pos/models/pos_variant.dart';

void main() {
  final date = DateTime.utc(2026, 12, 21);

  test('category and menu item round-trip JSON', () {
    final category = PosCategory(id: 'c1', name: 'Food',
      createdAt: date, updatedAt: date);
    expect(PosCategory.fromJson(category.toJson()).name, 'Food');

    final item = PosMenuItem(id: 'm1', categoryId: 'c1', name: 'Biriyani',
      basePrice: 180, gstPercent: 5,
      variants: const [PosVariant(id: 'v1', name: 'Full', price: 220)]);
    final restored = PosMenuItem.fromJson(item.toJson());
    expect(restored.variants.single.price, 220);
    expect(restored.gstPercent, 5);
  });

  test('order preserves item price and tax snapshots', () {
    final order = PosOrder(id: 'o1', orderNumber: 'O-1',
      orderType: PosOrderType.dineIn, status: PosOrderStatus.running,
      items: const [PosOrderItem(menuItemId: 'm1', itemName: 'Biriyani',
        unitPrice: 180, gstPercent: 5, quantity: 2)],
      createdAt: date, updatedAt: date, tableId: 't1');
    final restored = PosOrder.fromJson(order.toJson());
    expect(restored.items.single.unitPrice, 180);
    expect(restored.items.single.gstPercent, 5);
    expect(restored.tableId, 't1');
  });

  test('table and KOT round-trip JSON', () {
    final table = PosTable(id: 't1', areaId: 'a1', name: 'Table 1',
      status: PosTableStatus.occupied, activeOrderId: 'o1');
    expect(PosTable.fromJson(table.toJson()).status, PosTableStatus.occupied);

    final kot = PosKot(id: 'k1', orderId: 'o1', kotNumber: 'K-1',
      sequence: 1, items: const [PosOrderItem(menuItemId: 'm1',
        itemName: 'Tea', unitPrice: 20, gstPercent: 5, quantity: 2)],
      createdAt: date, isDelta: true);
    expect(PosKot.fromJson(kot.toJson()).isDelta, isTrue);
  });

  test('payment labels match legacy Daybook names', () {
    expect(PosPaymentMode.values.map((e) => e.daybookLabel).toList(),
      ['Cash', 'UPI', 'Card', 'Bank Transfer', 'Credit', 'Others']);
  });

  test('sync record round-trip JSON', () {
    final record = PosDaybookSyncRecord(posBillId: 'p1',
      daybookBillNumber: '1001', orderId: 'o1', amount: 250,
      payments: const [PosPayment(mode: PosPaymentMode.upi, amount: 250)],
      billDate: date);
    final restored = PosDaybookSyncRecord.fromJson(record.toJson());
    expect(restored.payments.single.mode, PosPaymentMode.upi);
    expect(restored.amount, 250);
  });
}
