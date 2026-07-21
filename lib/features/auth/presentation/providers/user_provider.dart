import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/user_model.dart';

final userProvider = Provider<UserModel?>((ref) {
  // Mock current user
  return const UserModel(
    id: '1',
    fullName: 'Tiá»n LÃª',
    avatarUrl: '',
  );
});
