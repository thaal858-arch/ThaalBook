class PosVariant {
  const PosVariant({
    required this.id,
    required this.name,
    required this.price,
    this.gstPercent = 0,
    this.isActive = true,
  });

  final String id;
  final String name;
  final double price;
  final double gstPercent;
  final bool isActive;

  Map<String, dynamic> toJson() => {
    'id': id, 'name': name, 'price': price,
    'gstPercent': gstPercent, 'isActive': isActive,
  };

  factory PosVariant.fromJson(Map<String, dynamic> json) => PosVariant(
    id: json['id'] as String,
    name: json['name'] as String,
    price: (json['price'] as num).toDouble(),
    gstPercent: (json['gstPercent'] as num?)?.toDouble() ?? 0,
    isActive: json['isActive'] as bool? ?? true,
  );
}
