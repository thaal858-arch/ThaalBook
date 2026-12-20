import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thaal_book/pos/models/pos_order.dart';
import 'package:thaal_book/pos/models/pos_order_item.dart';
import 'package:thaal_book/pos/models/pos_table.dart';
import 'package:thaal_book/pos/repositories/pos_order_repository.dart';
import 'package:thaal_book/pos/repositories/pos_table_repository.dart';
import 'package:thaal_book/pos/services/pos_kot_service.dart';
import 'package:thaal_book/pos/storage/pos_storage_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<PosStorageService> createStorage() async {
    SharedPreferences.setMockInitialValues({});
    return PosStorageService(await SharedPreferences.getInstance());
  }

  test('order lifecycle updates table status', () async {
    final store = await createStorage();
    final tables = PosTableRepository(store);
    await tables.save(
      const PosTable(id: 't1', areaId: 'hall', name: 'T1'),
    );
    final orders = PosOrderRepository(store, tables);
    final order = await orders.openOrder(
      orderNumber: 'O-1',
      orderType: PosOrderType.dineIn,
      tableId: 't1',
    );

    expect(tables.getAll().single.status, PosTableStatus.occupied);
    final updated = await orders.updateItems(order.id, [
      const PosOrderItem(
        menuItemId: 'tea',
        itemName: 'Tea',
        unitPrice: 20,
        gstPercent: 5,
        quantity: 2,
      ),
    ]);
    expect(updated.items.single.quantity, 2);

    await orders.markBilled(order.id);
    expect(orders.findById(order.id)!.status, PosOrderStatus.billed);
    expect(tables.getAll().single.status, PosTableStatus.available);
  });

  test('delta KOT includes only new and increased quantities once', () async {
    final store = await createStorage();
    final kotService = PosKotService(store);
    final order = PosOrder(
      id: 'order-1',
      orderNumber: 'O-1',
      orderType: PosOrderType.takeaway,
      status: PosOrderStatus.running,
      items: const [
        PosOrderItem(
          menuItemId: 'tea',
          itemName: 'Tea',
          unitPrice: 20,
          gstPercent: 5,
          quantity: 2,
        ),
      ],
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
    );

    await kotService.createInitialKot(order);
    final changed = PosOrder(
      id: order.id,
      orderNumber: order.orderNumber,
      orderType: order.orderType,
      status: order.status,
      items: [
        ...order.items,
        const PosOrderItem(
          menuItemId: 'coffee',
          itemName: 'Coffee',
          unitPrice: 30,
          gstPercent: 5,
          quantity: 1,
        ),
        const PosOrderItem(
          menuItemId: 'tea',
          itemName: 'Tea',
          unitPrice: 20,
          gstPercent: 5,
          quantity: 3,
        ),
      ],
      createdAt: order.createdAt,
      updatedAt: DateTime.now(),
    );

    final delta = await kotService.createDeltaKot(changed);
    expect(delta, isNotNull);
    expect(
      delta!.items.map((item) => '${item.itemName}:${item.quantity}'),
      containsAll(['Coffee:1', 'Tea:1']),
    );
    expect(await kotService.createDeltaKot(changed), isNull);
    expect(kotService.forOrder(order.id), hasLength(2));
  });
}
