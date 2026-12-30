class FamilyMemberModel {
  const FamilyMemberModel({
    required this.id,
    required this.name,
    required this.role,
    required this.isMe,
    required this.isCreator,
    this.isMyCaregiver = false,
  });

  final String id, name, role;
  final bool isMe, isCreator;

  /// I let this member follow my medicines and get my missed-dose alerts.
  final bool isMyCaregiver;

  factory FamilyMemberModel.fromJson(Map<String, dynamic> json) =>
      FamilyMemberModel(
        id: json['id'] as String,
        name: json['name'] as String,
        role: json['role'] as String,
        isMe: json['isMe'] as bool,
        isCreator: json['isCreator'] as bool,
        isMyCaregiver: json['isMyCaregiver'] as bool? ?? false,
      );
}
