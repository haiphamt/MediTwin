class UserModel {
  final String id;
  final String fullName;
  final String avatarUrl;
  final int age;
  final String phone;
  final String email;
  final String gender;

  const UserModel({
    required this.id,
    required this.fullName,
    required this.avatarUrl,
    this.age = 28,
    this.phone = '0987 654 321',
    this.email = 'user@gmail.com',
    this.gender = 'Nam',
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
  }) {
    return UserModel(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      age: age ?? this.age,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      gender: gender ?? this.gender,
    );
  }
}
