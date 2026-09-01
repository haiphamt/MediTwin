import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../domain/entities/verification.dart';
import '../../domain/repositories/verification_repository.dart';
import '../../data/repositories/verification_repository_impl.dart';
import '../../data/repositories/verification_repository_mock_impl.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../../shared/enums/verification_status.dart'
    as import_verification_status;

final verificationRepoProvider = Provider<VerificationRepository>((ref) {
  if (AppConstants.useMockData) {
    return VerificationRepositoryMockImpl();
  }
  return VerificationRepositoryImpl();
});

class VerificationState {
  final bool isLoading;
  final Verification? verification;
  final String? error;
  const VerificationState({
    this.isLoading = false,
    this.verification,
    this.error,
  });

  VerificationState copyWith({
    bool? isLoading,
    Verification? verification,
    String? error,
  }) => VerificationState(
    isLoading: isLoading ?? this.isLoading,
    verification: verification ?? this.verification,
    error: error,
  );
}

final verificationProvider =
    NotifierProvider<VerificationNotifier, VerificationState>(
      VerificationNotifier.new,
    );

class VerificationNotifier extends Notifier<VerificationState> {
  @override
  VerificationState build() {
    // We defer the API call so it doesn't run during Provider initialization.
    Future.microtask(() => checkStatus());
    return const VerificationState(isLoading: true);
  }

  Future<void> checkStatus() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final v = await ref.read(verificationRepoProvider).getStatus();
      state = VerificationState(verification: v);

      // Update auth state so router can redirect if approved
      // Using ref.read to avoid circular dependency
      if (v.status == 'approved' ||
          v.status == 'pending' ||
          v.status == 'rejected') {
        import_verification_status.VerificationStatus parsedStatus =
            import_verification_status.VerificationStatus.none;
        if (v.status == 'approved')
          parsedStatus = import_verification_status.VerificationStatus.approved;
        if (v.status == 'pending')
          parsedStatus = import_verification_status.VerificationStatus.pending;
        if (v.status == 'rejected')
          parsedStatus = import_verification_status.VerificationStatus.rejected;

        ref.read(authProvider.notifier).updateUserStatus(parsedStatus);
      }
    } catch (e) {
      state = VerificationState(
        error: e.toString().replaceAll('Exception: ', ''),
      );
    }
  }

  Future<void> submit(
    String licenseNumber,
    String specialty,
    String workplace,
    String evidenceFileURL,
  ) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await ref
          .read(verificationRepoProvider)
          .submitVerification(
            licenseNumber,
            specialty,
            workplace,
            evidenceFileURL,
          );
      await checkStatus();
    } catch (e) {
      state = VerificationState(
        error: e.toString().replaceAll('Exception: ', ''),
      );
    }
  }
}
