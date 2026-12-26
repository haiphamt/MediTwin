class FamilyModel {
  final String id;
  final String name;
  final int memberCount;
  final String role;
  final bool canDisband;
  bool get canManage => role == 'manager';

  const FamilyModel({
    required this.id,
    required this.name,
    required this.memberCount,
    required this.role,
    this.canDisband = false,
  });

  factory FamilyModel.fromJson(Map<String, dynamic> json) => FamilyModel(
    id: json['id'] as String,
    name: json['name'] as String,
    memberCount: json['memberCount'] as int,
    role: json['role'] as String,
    canDisband: json['canDisband'] as bool,
  );
}

class FamilyStockItem {
  const FamilyStockItem({
    required this.id,
    required this.name,
    required this.unit,
    required this.quantity,
  });
  final String id, name, unit;
  final num quantity;

  factory FamilyStockItem.fromJson(Map<String, dynamic> json) =>
      FamilyStockItem(
        id: json['id'] as String,
        name: json['name'] as String,
        unit: json['unit'] as String,
        quantity: json['quantity'] as num,
      );
}

class FamilyStockMovement {
  const FamilyStockMovement({
    required this.actor,
    required this.delta,
    required this.createdAt,
    required this.reason,
  });
  final String actor, reason;
  final num delta;
  final DateTime createdAt;

  factory FamilyStockMovement.fromJson(Map<String, dynamic> json) =>
      FamilyStockMovement(
        actor: json['actor'] as String,
        delta: json['delta'] as num,
        createdAt: DateTime.parse(json['createdAt'] as String).toLocal(),
        reason: json['reason'] as String,
      );
}
