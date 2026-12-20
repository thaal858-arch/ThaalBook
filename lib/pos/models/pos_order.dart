import 'pos_order_item.dart';

enum PosOrderType { dineIn, takeaway, delivery }
enum PosOrderStatus { draft, running, kotSent, billed, cancelled }

class PosOrder {
  const PosOrder({
    required this.id,
    required this.orderNumber,
    required this.orderType,
    required this.status,
    required this.items,
    required this.createdAt,
    required this.updatedAt,
    this.tableId,
    this.customerName,
    this.customerMobile,
    this.deliveryAddress,
    this.itemDiscount = 0,
    this.billDiscount = 0,
    this.deliveryCharge = 0,
    this.containerCharge = 0,
    this.tip = 0,
  });

  final String id;
  final String orderNumber;
  final PosOrderType orderType;
  final PosOrderStatus status;
  final List<PosOrderItem> items;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? tableId;
  final String? customerName;
  final String? customerMobile;
  final String? deliveryAddress;
  final double itemDiscount;
  final double billDiscount;
  final double deliveryCharge;
  final double containerCharge;
  final double tip;

  Map<String, dynamic> toJson() => {
    'id': id, 'orderNumber': orderNumber, 'orderType': orderType.name,
    'status': status.name, 'items': items.map((e) => e.toJson()).toList(),
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(), 'tableId': tableId,
    'customerName': customerName, 'customerMobile': customerMobile,
    'deliveryAddress': deliveryAddress, 'itemDiscount': itemDiscount,
    'billDiscount': billDiscount, 'deliveryCharge': deliveryCharge,
    'containerCharge': containerCharge, 'tip': tip,
  };

  factory PosOrder.fromJson(Map<String, dynamic> json) => PosOrder(
    id: json['id'] as String,
    orderNumber: json['orderNumber'] as String,
    orderType: PosOrderType.values.byName(json['orderType'] as String),
    status: PosOrderStatus.values.byName(json['status'] as String),
    items: (json['items'] as List<dynamic>)
      .map((e) => PosOrderItem.fromJson(Map<String, dynamic>.from(e as Map)))
      .toList(),
    createdAt: DateTime.parse(json['createdAt'] as String),
    updatedAt: DateTime.parse(json['updatedAt'] as String),
    tableId: json['tableId'] as String?,
    customerName: json['customerName'] as String?,
    customerMobile: json['customerMobile'] as String?,
    deliveryAddress: json['deliveryAddress'] as String?,
    itemDiscount: (json['itemDiscount'] as num?)?.toDouble() ?? 0,
    billDiscount: (json['billDiscount'] as num?)?.toDouble() ?? 0,
    deliveryCharge: (json['deliveryCharge'] as num?)?.toDouble() ?? 0,
    containerCharge: (json['containerCharge'] as num?)?.toDouble() ?? 0,
    tip: (json['tip'] as num?)?.toDouble() ?? 0,
  );
}
