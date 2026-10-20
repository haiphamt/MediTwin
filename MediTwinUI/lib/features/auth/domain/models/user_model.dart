class UserModel {
  final String id;
  final String fullName;
  final String avatarUrl;
  final int age;
  final String phone;
  final String email;
  final String gender;
  final String? profileId;

  const UserModel({
    required this.id,
    required this.fullName,
    required this.avatarUrl,
    this.age = 0,
    this.phone = '',
    this.email = '',
    this.gender = '',
    this.profileId,
  });

  String get name => fullName;

  UserModel copyWith({
    String? id,
    String? fullName,
    String? avatarUrl,
    int? age,
    String? phone,
    String? email,
    String? gender,
    String? profileId,
  }) {
    return UserModel(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      age: age ?? this.age,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      gender: gender ?? this.gender,
      profileId: profileId ?? this.profileId,
    );
  }
}
