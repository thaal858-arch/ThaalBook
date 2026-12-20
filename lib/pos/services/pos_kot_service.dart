import '../models/pos_kot.dart';
import '../models/pos_order.dart';
import '../models/pos_order_item.dart';
import '../storage/pos_storage_service.dart';

class PosKotService {
  PosKotService(this.storage);

  final PosStorageService storage;

  List<PosKot> forOrder(String orderId) =>
      storage.loadKots().where((kot) => kot.orderId == orderId).toList();

  Future<PosKot?> createInitialKot(PosOrder order) async {
    if (forOrder(order.id).isNotEmpty) return null;
    if (order.items.isEmpty) return null;
    return _saveKot(order, order.items, false);
  }

  Future<PosKot?> createDeltaKot(PosOrder order) async {
    final previous = forOrder(order.id);
    final sent = <String, int>{};
    for (final kot in previous) {
      for (final item in kot.items) {
        final key = _key(item);
        sent[key] = (sent[key] ?? 0) + item.quantity;
      }
    }
    final delta = <PosOrderItem>[];
    for (final item in order.items) {
      final increase = item.quantity - (sent[_key(item)] ?? 0);
      if (increase > 0) {
        delta.add(_copyWithQuantity(item, increase));
      }
    }
    if (delta.isEmpty) return null;
    return _saveKot(order, delta, true);
  }

  Future<PosKot> _saveKot(
    PosOrder order,
    List<PosOrderItem> items,
    bool isDelta,
  ) async {
    final all = storage.loadKots();
    final sequence = all
            .where((kot) => kot.orderId == order.id)
            .fold<int>(0, (max, kot) => kot.sequence > max ? kot.sequence : max) +
        1;
    final kot = PosKot(
      id: '${order.id}-K$sequence',
      orderId: order.id,
      kotNumber: '${order.orderNumber}-$sequence',
      sequence: sequence,
      items: List.unmodifiable(items),
      createdAt: DateTime.now(),
      isDelta: isDelta,
    );
    await storage.saveKots([...all, kot]);
    return kot;
  }

  String _key(PosOrderItem item) =>
      '${item.menuItemId}::${item.variantId ?? ''}';

  PosOrderItem _copyWithQuantity(PosOrderItem item, int quantity) =>
      PosOrderItem(
        menuItemId: item.menuItemId,
        itemName: item.itemName,
        variantId: item.variantId,
        variantName: item.variantName,
        unitPrice: item.unitPrice,
        gstPercent: item.gstPercent,
        quantity: quantity,
        discountAmount: item.discountAmount,
        specialNote: item.specialNote,
      );
}
