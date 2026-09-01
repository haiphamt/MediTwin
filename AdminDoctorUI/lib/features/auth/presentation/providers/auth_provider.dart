import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../shared/enums/verification_status.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../data/repositories/auth_repository_mock_impl.dart';

// Inject either Mock or Real implementation based on the flag
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  if (AppConstants.useMockData) {
    return AuthRepositoryMockImpl();
  }
  return AuthRepositoryImpl();
});

/// Auth state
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

final authProvider = NotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);

class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() => const AuthState();

  Future<void> login(String email, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final user = await ref
          .read(authRepositoryProvider)
          .login(email, password);
      // Simulate saving token
      state = AuthState(isLoggedIn: true, user: user);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString().replaceAll('Exception: ', ''),
      );
    }
  }

  Future<void> register(
    String fullName,
    String email,
    String phoneNumber,
    String password,
    String role,
  ) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final user = await ref
          .read(authRepositoryProvider)
          .register(fullName, email, phoneNumber, password, role);
      // Automatically login after successful registration for better UX, or just set state
      state = AuthState(isLoggedIn: true, user: user);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString().replaceAll('Exception: ', ''),
      );
    }
  }

  void logout() {
    ref.read(authRepositoryProvider).logout();
    state = const AuthState();
  }

  void updateUserStatus(VerificationStatus newStatus) {
    if (state.user != null) {
      final updatedUser = AuthUser(
        userID: state.user!.userID,
        fullName: state.user!.fullName,
        email: state.user!.email,
        phoneNumber: state.user!.phoneNumber,
        avatarURL: state.user!.avatarURL,
        role: state.user!.role,
        status: newStatus,
      );
      state = state.copyWith(user: updatedUser);
    }
  }
}
