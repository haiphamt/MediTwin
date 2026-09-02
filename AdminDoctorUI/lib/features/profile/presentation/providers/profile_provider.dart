import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../shared/enums/verification_status.dart'
    as import_verification_status;
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../domain/entities/profile_entities.dart';
import '../../domain/repositories/profile_repository.dart';
import '../../data/repositories/profile_repository_impl.dart';
import '../../data/repositories/profile_repository_mock_impl.dart';

final profileRepoProvider = Provider<ProfileRepository>((ref) {
  final user = ref.watch(authProvider).user;
  if (AppConstants.useMockData) {
    return ProfileRepositoryMockImpl(currentUserID: user?.userID ?? 'unknown');
  }
  return ProfileRepositoryImpl();
});

class ProfileState {
  final bool isLoading;
  final DoctorProfile? profile;
  final NotificationSettings? notificationSettings;
  final String? error;
  final bool isSaving;

  const ProfileState({
    this.isLoading = false,
    this.profile,
    this.notificationSettings,
    this.error,
    this.isSaving = false,
  });

  ProfileState copyWith({
    bool? isLoading,
    DoctorProfile? profile,
    NotificationSettings? notificationSettings,
    String? error,
    bool? isSaving,
  }) {
    return ProfileState(
      isLoading: isLoading ?? this.isLoading,
      profile: profile ?? this.profile,
      notificationSettings: notificationSettings ?? this.notificationSettings,
      error: error,
      isSaving: isSaving ?? this.isSaving,
    );
  }
}

class ProfileNotifier extends Notifier<ProfileState> {
  @override
  ProfileState build() {
    Future.microtask(() => loadProfile());
    return const ProfileState(isLoading: true);
  }

  Future<void> loadProfile() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final repo = ref.read(profileRepoProvider);
      final profile = await repo.getDoctorProfile();
      final settings = await repo.getNotificationSettings();
      state = state.copyWith(
        isLoading: false,
        profile: profile,
        notificationSettings: settings,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString().replaceAll('Exception: ', ''),
      );
    }
  }

  Future<void> updatePersonalInfo({
    required String fullName,
    required String email,
    required String phoneNumber,
    String? avatarURL,
  }) async {
    state = state.copyWith(isSaving: true, error: null);
    try {
      final repo = ref.read(profileRepoProvider);
      final updated = await repo.updatePersonalInfo(
        fullName: fullName,
        email: email,
        phoneNumber: phoneNumber,
        avatarURL: avatarURL,
      );
      state = state.copyWith(isSaving: false, profile: updated);
    } catch (e) {
      state = state.copyWith(
        isSaving: false,
        error: e.toString().replaceAll('Exception: ', ''),
      );
      rethrow; // rethrow for UI to show snackbar
    }
  }

  Future<void> updateVerification({
    required String licenseNumber,
    required String specialty,
    required String workplace,
    required String evidenceFileURL,
  }) async {
    state = state.copyWith(isSaving: true, error: null);
    try {
      final repo = ref.read(profileRepoProvider);
      final updated = await repo.updateVerification(
        licenseNumber: licenseNumber,
        specialty: specialty,
        workplace: workplace,
        evidenceFileURL: evidenceFileURL,
      );

      // Update AuthProvider's user status as well since it changed to pending
      ref
          .read(authProvider.notifier)
          .updateUserStatus(
            import_verification_status.VerificationStatus.pending,
          );

      state = state.copyWith(isSaving: false, profile: updated);
    } catch (e) {
      state = state.copyWith(
        isSaving: false,
        error: e.toString().replaceAll('Exception: ', ''),
      );
      rethrow;
    }
  }

  Future<void> updateNotificationSettings(
    NotificationSettings newSettings,
  ) async {
    // Optimistic update
    final oldSettings = state.notificationSettings;
    state = state.copyWith(notificationSettings: newSettings);

    try {
      final repo = ref.read(profileRepoProvider);
      await repo.updateNotificationSettings(newSettings);
    } catch (e) {
      // Revert on error
      state = state.copyWith(
        notificationSettings: oldSettings,
        error: e.toString().replaceAll('Exception: ', ''),
      );
    }
  }
}

final profileProvider = NotifierProvider<ProfileNotifier, ProfileState>(
  ProfileNotifier.new,
);
