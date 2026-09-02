class FamilyMemberModel {
  final String name;
  final String role; // 'Quản lý' or 'Thành viên'
  final String avatarColorHex; // Color hex representation (e.g. '#2196F3')
  final bool isMe;
  final bool canViewMedicine;
  final bool canViewLabs;
  final bool canReceiveReminders;
  final bool hasSharedMedicine;
  final bool hasSharedReminders;
  final bool isRemindersEnabled;

  const FamilyMemberModel({
    required this.name,
    required this.role,
    required this.avatarColorHex,
    required this.isMe,
    this.canViewMedicine = true,
    this.canViewLabs = false,
    this.canReceiveReminders = true,
    this.hasSharedMedicine = false,
    this.hasSharedReminders = false,
    this.isRemindersEnabled = false,
  });

  FamilyMemberModel copyWith({
    String? name,
    String? role,
    String? avatarColorHex,
    bool? isMe,
    bool? canViewMedicine,
    bool? canViewLabs,
    bool? canReceiveReminders,
    bool? hasSharedMedicine,
    bool? hasSharedReminders,
    bool? isRemindersEnabled,
  }) {
    return FamilyMemberModel(
      name: name ?? this.name,
      role: role ?? this.role,
      avatarColorHex: avatarColorHex ?? this.avatarColorHex,
      isMe: isMe ?? this.isMe,
      canViewMedicine: canViewMedicine ?? this.canViewMedicine,
      canViewLabs: canViewLabs ?? this.canViewLabs,
      canReceiveReminders: canReceiveReminders ?? this.canReceiveReminders,
      hasSharedMedicine: hasSharedMedicine ?? this.hasSharedMedicine,
      hasSharedReminders: hasSharedReminders ?? this.hasSharedReminders,
      isRemindersEnabled: isRemindersEnabled ?? this.isRemindersEnabled,
    );
  }
}
