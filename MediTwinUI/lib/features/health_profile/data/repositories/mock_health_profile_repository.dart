import '../../domain/models/health_profile_model.dart';
import '../../domain/repositories/health_profile_repository.dart';

class MockHealthProfileRepositoryImpl implements HealthProfileRepository {
  HealthProfileModel _mockProfile = HealthProfileModel(
    id: 'hp_01',
    userId: 'u_01',
    height: 175.0,
    weight: 70.0,
    bloodType: 'O+',
    allergies: ['Hải sản', 'Lông mèo', 'Penicillin'],
    conditions: ['Huyết áp hơi cao'],
    lastUpdated: DateTime.now(),
  );

  @override
  Future<HealthProfileModel> getProfile(String userId) async {
    // Giả lập delay mạng
    await Future.delayed(const Duration(milliseconds: 800));
    return _mockProfile;
  }

  @override
  Future<void> updateProfile(HealthProfileModel profile) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _mockProfile = profile;
  }
}
