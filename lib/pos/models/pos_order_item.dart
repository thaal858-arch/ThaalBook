class PosOrderItem {
  const PosOrderItem({
    required this.menuItemId,
    required this.itemName,
    required this.unitPrice,
    required this.gstPercent,
    required this.quantity,
    this.variantId,
    this.variantName,
    this.discountAmount = 0,
    this.specialNote = '',
  });

  final String menuItemId;
  final String itemName;
  final String? variantId;
  final String? variantName;
  final double unitPrice;
  final double gstPercent;
  final int quantity;
  final double discountAmount;
  final String specialNote;

  Map<String, dynamic> toJson() => {
    'menuItemId': menuItemId, 'itemName': itemName,
    'variantId': variantId, 'variantName': variantName,
    'unitPrice': unitPrice, 'gstPercent': gstPercent,
    'quantity': quantity, 'discountAmount': discountAmount,
    'specialNote': specialNote,
  };

  factory PosOrderItem.fromJson(Map<String, dynamic> json) => PosOrderItem(
    menuItemId: json['menuItemId'] as String,
    itemName: json['itemName'] as String,
    variantId: json['variantId'] as String?,
    variantName: json['variantName'] as String?,
    unitPrice: (json['unitPrice'] as num).toDouble(),
    gstPercent: (json['gstPercent'] as num).toDouble(),
    quantity: (json['quantity'] as num).toInt(),
    discountAmount: (json['discountAmount'] as num?)?.toDouble() ?? 0,
    specialNote: json['specialNote'] as String? ?? '',
  );
}
