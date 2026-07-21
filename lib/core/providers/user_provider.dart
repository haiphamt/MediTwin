import 'package:flutter_riverpod/flutter_riverpod.dart';

class UserModel {
  final String id;
  final String name;

  UserModel({required this.id, required this.name});
}

final userProvider = Provider<UserModel?>((ref) {
  // Mock data for currently logged in user
  return UserModel(id: '1', name: 'Tiá»n LÃª');
});
