import '../../domain/models/health_profile_model.dart';
import '../../domain/repositories/health_profile_repository.dart';

class MockHealthProfileRepositoryImpl implements HealthProfileRepository {
  HealthProfileModel _mockProfile = HealthProfileModel(
    id: 'hp_01',
    userId: 'u_01',
    height: 175.0,
    weight: 70.0,
    bloodType: 'O+',
    allergies: ['Háº£i sáº£n', 'LÃ´ng mÃ¨o', 'Penicillin'],
    conditions: ['Huyáº¿t Ã¡p hÆ¡i cao'],
    lastUpdated: DateTime.now(),
  );

  @override
  Future<HealthProfileModel> getProfile(String userId) async {
    // Giáº£ láº­p delay máº¡ng
    await Future.delayed(const Duration(milliseconds: 800));
    return _mockProfile;
  }

  @override
  Future<void> updateProfile(HealthProfileModel profile) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _mockProfile = profile;
  }
}
