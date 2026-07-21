import '../models/health_profile_model.dart';

abstract class HealthProfileRepository {
  Future<HealthProfileModel> getProfile(String userId);
  Future<void> updateProfile(HealthProfileModel profile);
}
