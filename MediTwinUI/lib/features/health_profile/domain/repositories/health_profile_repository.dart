import '../models/health_profile_model.dart';

abstract class HealthProfileRepository {
  Future<HealthProfileModel> getProfile();
  Future<HealthProfileModel> updateProfile(HealthProfileModel profile);
}
