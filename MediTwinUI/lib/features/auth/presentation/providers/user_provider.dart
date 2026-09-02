import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/user_model.dart';

class UserNotifier extends Notifier<UserModel?> {
  @override
  UserModel? build() {
    return const UserModel(
      id: '1',
      fullName: 'Tiền Lê',
      avatarUrl: '',
      age: 28,
      phone: '0987 654 321',
      email: 'user@gmail.com',
      gender: 'Nam',
    );
  }

  @override
  set state(UserModel? value) => super.state = value;
}

final userProvider = NotifierProvider<UserNotifier, UserModel?>(() {
  return UserNotifier();
});
