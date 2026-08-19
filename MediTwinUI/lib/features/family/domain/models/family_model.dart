class FamilyModel {
  final String id;
  final String name;
  final int memberCount;
  final String role; // 'Owner' or 'Member'

  const FamilyModel({
    required this.id,
    required this.name,
    required this.memberCount,
    required this.role,
  });

  FamilyModel copyWith({
    String? id,
    String? name,
    int? memberCount,
    String? role,
  }) {
    return FamilyModel(
      id: id ?? this.id,
      name: name ?? this.name,
      memberCount: memberCount ?? this.memberCount,
      role: role ?? this.role,
    );
  }
}
