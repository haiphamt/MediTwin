import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/auth/auth_session.dart';
import '../../domain/models/user_model.dart';

UserModel? initialAuthenticatedUser;

class UserNotifier extends Notifier<UserModel?> {
  @override
  UserModel? build() {
    void changed() {
      initialAuthenticatedUser = null;
      ref.invalidateSelf();
    }
    authSession.addListener(changed);
    ref.onDispose(() => authSession.removeListener(changed));
    final user = authSession.user;
    return user == null
        ? initialAuthenticatedUser
        : UserModel(
            id: user['id'] as String,
            fullName: user['display_name'] as String? ?? '',
            avatarUrl: '',
            email: user['email'] as String? ?? '',
            profileId: user['profile_id'] as String?,
          );
  }

  @override
  set state(UserModel? value) => super.state = value;
}

final userProvider = NotifierProvider<UserNotifier, UserModel?>(
  UserNotifier.new,
);
