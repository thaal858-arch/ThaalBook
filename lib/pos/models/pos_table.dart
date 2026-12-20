enum PosTableStatus { available, occupied, billed }

class PosTable {
  const PosTable({
    required this.id,
    required this.areaId,
    required this.name,
    this.capacity = 4,
    this.status = PosTableStatus.available,
    this.activeOrderId,
  });

  final String id;
  final String areaId;
  final String name;
  final int capacity;
  final PosTableStatus status;
  final String? activeOrderId;

  Map<String, dynamic> toJson() => {
    'id': id, 'areaId': areaId, 'name': name, 'capacity': capacity,
    'status': status.name, 'activeOrderId': activeOrderId,
  };

  factory PosTable.fromJson(Map<String, dynamic> json) => PosTable(
    id: json['id'] as String,
    areaId: json['areaId'] as String,
    name: json['name'] as String,
    capacity: (json['capacity'] as num?)?.toInt() ?? 4,
    status: PosTableStatus.values.firstWhere(
      (v) => v.name == json['status'],
      orElse: () => PosTableStatus.available,
    ),
    activeOrderId: json['activeOrderId'] as String?,
  );
}
