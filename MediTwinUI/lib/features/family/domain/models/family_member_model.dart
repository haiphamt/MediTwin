class FamilyMemberModel {
  final String name;
  final String role; // 'Quản lý' or 'Thành viên'
  final String avatarColorHex; // Color hex representation (e.g. '#2196F3')
  final bool isMe;
  final bool canViewMedicine;
  final bool canViewLabs;

  const FamilyMemberModel({
    required this.name,
    required this.role,
    required this.avatarColorHex,
    required this.isMe,
    this.canViewMedicine = true,
    this.canViewLabs = false,
  });

  FamilyMemberModel copyWith({
    String? name,
    String? role,
    String? avatarColorHex,
    bool? isMe,
    bool? canViewMedicine,
    bool? canViewLabs,
  }) {
    return FamilyMemberModel(
      name: name ?? this.name,
      role: role ?? this.role,
      avatarColorHex: avatarColorHex ?? this.avatarColorHex,
      isMe: isMe ?? this.isMe,
      canViewMedicine: canViewMedicine ?? this.canViewMedicine,
      canViewLabs: canViewLabs ?? this.canViewLabs,
    );
  }
}
