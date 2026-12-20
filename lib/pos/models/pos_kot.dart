import 'pos_order_item.dart';

enum PosKotStatus { pending, printed, cancelled }

class PosKot {
  const PosKot({
    required this.id,
    required this.orderId,
    required this.kotNumber,
    required this.sequence,
    required this.items,
    required this.createdAt,
    this.isDelta = false,
    this.status = PosKotStatus.pending,
    this.printedAt,
  });

  final String id;
  final String orderId;
  final String kotNumber;
  final int sequence;
  final List<PosOrderItem> items;
  final DateTime createdAt;
  final bool isDelta;
  final PosKotStatus status;
  final DateTime? printedAt;

  Map<String, dynamic> toJson() => {
    'id': id, 'orderId': orderId, 'kotNumber': kotNumber,
    'sequence': sequence, 'items': items.map((e) => e.toJson()).toList(),
    'createdAt': createdAt.toIso8601String(), 'isDelta': isDelta,
    'status': status.name, 'printedAt': printedAt?.toIso8601String(),
  };

  factory PosKot.fromJson(Map<String, dynamic> json) => PosKot(
    id: json['id'] as String,
    orderId: json['orderId'] as String,
    kotNumber: json['kotNumber'] as String,
    sequence: (json['sequence'] as num).toInt(),
    items: (json['items'] as List<dynamic>)
      .map((e) => PosOrderItem.fromJson(Map<String, dynamic>.from(e as Map)))
      .toList(),
    createdAt: DateTime.parse(json['createdAt'] as String),
    isDelta: json['isDelta'] as bool? ?? false,
    status: PosKotStatus.values.byName(json['status'] as String),
    printedAt: json['printedAt'] == null
      ? null : DateTime.parse(json['printedAt'] as String),
  );
}
