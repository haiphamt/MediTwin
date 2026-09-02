import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/health_profile_model.dart';
import '../../domain/repositories/health_profile_repository.dart';
import '../../data/repositories/mock_health_profile_repository.dart';

final healthProfileRepositoryProvider = Provider<HealthProfileRepository>((
  ref,
) {
  return MockHealthProfileRepositoryImpl();
});

final healthProfileProvider =
    AsyncNotifierProvider<HealthProfileNotifier, HealthProfileModel>(
      () => HealthProfileNotifier(),
    );

class HealthProfileNotifier extends AsyncNotifier<HealthProfileModel> {
  @override
  Future<HealthProfileModel> build() async {
    final repository = ref.watch(healthProfileRepositoryProvider);
    // Hardcode userId for now as we don't have Auth feature yet
    return repository.getProfile('u_01');
  }

  Future<void> updateProfile(HealthProfileModel newProfile) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repository = ref.read(healthProfileRepositoryProvider);
      await repository.updateProfile(newProfile);
      return newProfile;
    });
  }
}
