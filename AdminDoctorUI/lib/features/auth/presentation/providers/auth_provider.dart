import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/auth/auth_session.dart';
import '../../../../shared/enums/user_role.dart';
import '../../../../shared/enums/verification_status.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../data/repositories/auth_repository_impl.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepositoryImpl(),
);

class AuthState {
  final bool isLoggedIn;
  final bool isLoading;
  final AuthUser? user;
  final String? error;
  const AuthState({
    this.isLoggedIn = false,
    this.isLoading = false,
    this.user,
    this.error,
  });
  AuthState copyWith({
    bool? isLoggedIn,
    bool? isLoading,
    AuthUser? user,
    String? error,
  }) => AuthState(
    isLoggedIn: isLoggedIn ?? this.isLoggedIn,
    isLoading: isLoading ?? this.isLoading,
    user: user ?? this.user,
    error: error,
  );
}

AuthUser parseSessionUser(Map<String, dynamic> data) => AuthUser(
  userID: data['id'] as String,
  fullName: data['display_name'] as String,
  email: data['email'] as String,
  role: UserRole.values.byName(data['role'] as String),
  status: switch (data['verification_status']) {
    'verified' => VerificationStatus.approved,
    'pending' => VerificationStatus.pending,
    'rejected' || 'suspended' => VerificationStatus.rejected,
    _ => VerificationStatus.none,
  },
);
final authProvider = NotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);

class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() {
    void changed() {
      final user = authSession.user;
      state = AuthState(
        isLoggedIn: authSession.isLoggedIn,
        user: user == null ? null : parseSessionUser(user),
      );
    }

    authSession.addListener(changed);
    ref.onDispose(() => authSession.removeListener(changed));
    final user = authSession.user;
    return AuthState(
      isLoggedIn: authSession.isLoggedIn,
      user: user == null ? null : parseSessionUser(user),
    );
  }

  Future<void> login(String email, String password) async {
    if (state.isLoading) return;
    state = state.copyWith(isLoading: true);
    try {
      await authSession.login(email, password, role: 'doctor');
    } catch (error) {
      state = state.copyWith(isLoading: false, error: error.toString());
    }
  }

  Future<void> register(
    String fullName,
    String email,
    String phoneNumber,
    String password,
    String role,
  ) async {
    if (state.isLoading) return;
    state = state.copyWith(isLoading: true);
    try {
      await authSession.register(fullName, email, password, role: 'doctor');
    } catch (error) {
      state = state.copyWith(isLoading: false, error: error.toString());
    }
  }

  Future<void> logout() => authSession.logout();
  Future<void> refreshUser() => authSession.reloadUser();
  // Local UI state never grants permissions: the server rechecks verification.
  void updateUserStatus(VerificationStatus status) {
    authSession.reloadUser();
  }
}
