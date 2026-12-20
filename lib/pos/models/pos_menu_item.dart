import 'pos_variant.dart';

class PosMenuItem {
  const PosMenuItem({
    required this.id,
    required this.categoryId,
    required this.name,
    this.shortCode = '',
    this.description = '',
    required this.basePrice,
    this.gstPercent = 0,
    this.isActive = true,
    this.isOutOfStock = false,
    this.variants = const [],
  });

  final String id;
  final String categoryId;
  final String name;
  final String shortCode;
  final String description;
  final double basePrice;
  final double gstPercent;
  final bool isActive;
  final bool isOutOfStock;
  final List<PosVariant> variants;

  Map<String, dynamic> toJson() => {
    'id': id, 'categoryId': categoryId, 'name': name,
    'shortCode': shortCode, 'description': description,
    'basePrice': basePrice, 'gstPercent': gstPercent,
    'isActive': isActive, 'isOutOfStock': isOutOfStock,
    'variants': variants.map((v) => v.toJson()).toList(),
  };

  factory PosMenuItem.fromJson(Map<String, dynamic> json) => PosMenuItem(
    id: json['id'] as String,
    categoryId: json['categoryId'] as String,
    name: json['name'] as String,
    shortCode: json['shortCode'] as String? ?? '',
    description: json['description'] as String? ?? '',
    basePrice: (json['basePrice'] as num).toDouble(),
    gstPercent: (json['gstPercent'] as num?)?.toDouble() ?? 0,
    isActive: json['isActive'] as bool? ?? true,
    isOutOfStock: json['isOutOfStock'] as bool? ?? false,
    variants: (json['variants'] as List<dynamic>? ?? const [])
      .map((v) => PosVariant.fromJson(Map<String, dynamic>.from(v as Map)))
      .toList(),
  );
}
