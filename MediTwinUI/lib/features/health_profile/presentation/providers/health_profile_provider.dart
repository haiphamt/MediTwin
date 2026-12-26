import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/health_profile_model.dart';
import '../../domain/repositories/health_profile_repository.dart';
import '../../data/repositories/remote_health_repository.dart';
import '../../../../core/providers/user_provider.dart';

final healthProfileRepositoryProvider = Provider<HealthProfileRepository>((
  ref,
) {
  ref.watch(userProvider.select((user) => user?.id));
  return RemoteHealthRepository();
});

final healthProfileProvider =
    AsyncNotifierProvider<HealthProfileNotifier, HealthProfileModel>(
      () => HealthProfileNotifier(),
    );

class HealthProfileNotifier extends AsyncNotifier<HealthProfileModel> {
  @override
  Future<HealthProfileModel> build() async {
    final repository = ref.watch(healthProfileRepositoryProvider);
    return repository.getProfile();
  }

  Future<void> updateProfile(HealthProfileModel newProfile) async {
    final repository = ref.read(healthProfileRepositoryProvider);
    final saved = await repository.updateProfile(newProfile);
    if (ref.mounted &&
        identical(repository, ref.read(healthProfileRepositoryProvider))) {
      state = AsyncData(saved);
    }
  }
}
