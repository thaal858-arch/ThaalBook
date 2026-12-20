import '../models/pos_kot.dart';
import '../models/pos_order.dart';
import '../models/pos_order_item.dart';
import '../models/pos_table.dart';
import '../storage/pos_storage_service.dart';
import 'pos_table_repository.dart';

class PosOrderRepository {
  PosOrderRepository(this.storage, this.tableRepository);

  final PosStorageService storage;
  final PosTableRepository tableRepository;

  List<PosOrder> getAll() => storage.loadOrders();

  PosOrder? findById(String id) {
    for (final order in getAll()) {
      if (order.id == id) return order;
    }
    return null;
  }

  Future<PosOrder> openOrder({
    required String orderNumber,
    required PosOrderType orderType,
    String? tableId,
    String? customerName,
    String? customerMobile,
    String? deliveryAddress,
  }) async {
    if (orderType == PosOrderType.dineIn && tableId == null) {
      throw ArgumentError('Dine-in orders require a table');
    }
    if (tableId != null) {
      final table = tableRepository.getAll().where((t) => t.id == tableId);
      if (table.isEmpty) throw StateError('Table not found');
      if (table.first.status != PosTableStatus.available) {
        throw StateError('Table is not available');
      }
    }
    final now = DateTime.now();
    final order = PosOrder(
      id: now.microsecondsSinceEpoch.toString(),
      orderNumber: orderNumber,
      orderType: orderType,
      status: PosOrderStatus.running,
      items: const [],
      createdAt: now,
      updatedAt: now,
      tableId: tableId,
      customerName: customerName,
      customerMobile: customerMobile,
      deliveryAddress: deliveryAddress,
    );
    final orders = getAll()..add(order);
    await storage.saveOrders(orders);
    if (tableId != null) {
      await tableRepository.updateStatus(
        tableId,
        PosTableStatus.occupied,
        orderId: order.id,
      );
    }
    return order;
  }

  Future<PosOrder> updateItems(
    String orderId,
    List<PosOrderItem> items,
  ) async {
    final orders = getAll();
    final index = orders.indexWhere((order) => order.id == orderId);
    if (index < 0) throw StateError('Order not found');
    final current = orders[index];
    if (current.status == PosOrderStatus.billed ||
        current.status == PosOrderStatus.cancelled) {
      throw StateError('Closed orders cannot be edited');
    }
    if (items.any((item) => item.quantity < 1)) {
      throw ArgumentError('Item quantity must be at least one');
    }
    final updated = _copyWithItems(current, items);
    orders[index] = updated;
    await storage.saveOrders(orders);
    return updated;
  }

  Future<void> cancel(String orderId) async {
    await _close(orderId, PosOrderStatus.cancelled);
  }

  Future<void> markBilled(String orderId) async {
    await _close(orderId, PosOrderStatus.billed);
  }

  Future<void> _close(String orderId, PosOrderStatus status) async {
    final orders = getAll();
    final index = orders.indexWhere((order) => order.id == orderId);
    if (index < 0) throw StateError('Order not found');
    final order = orders[index];
    orders[index] = PosOrder(
      id: order.id,
      orderNumber: order.orderNumber,
      orderType: order.orderType,
      status: status,
      items: order.items,
      createdAt: order.createdAt,
      updatedAt: DateTime.now(),
      tableId: order.tableId,
      customerName: order.customerName,
      customerMobile: order.customerMobile,
      deliveryAddress: order.deliveryAddress,
      itemDiscount: order.itemDiscount,
      billDiscount: order.billDiscount,
      deliveryCharge: order.deliveryCharge,
      containerCharge: order.containerCharge,
      tip: order.tip,
    );
    await storage.saveOrders(orders);
    if (order.tableId != null) {
      await tableRepository.updateStatus(
        order.tableId!,
        PosTableStatus.available,
      );
    }
  }

  PosOrder _copyWithItems(PosOrder order, List<PosOrderItem> items) =>
      PosOrder(
        id: order.id,
        orderNumber: order.orderNumber,
        orderType: order.orderType,
        status: order.status,
        items: List.unmodifiable(items),
        createdAt: order.createdAt,
        updatedAt: DateTime.now(),
        tableId: order.tableId,
        customerName: order.customerName,
        customerMobile: order.customerMobile,
        deliveryAddress: order.deliveryAddress,
        itemDiscount: order.itemDiscount,
        billDiscount: order.billDiscount,
        deliveryCharge: order.deliveryCharge,
        containerCharge: order.containerCharge,
        tip: order.tip,
      );
}
