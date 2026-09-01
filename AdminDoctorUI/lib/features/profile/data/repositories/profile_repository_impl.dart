import '../../domain/entities/profile_entities.dart';
import '../../domain/repositories/profile_repository.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  @override
  Future<DoctorProfile> getDoctorProfile() async {
    throw UnimplementedError('API chưa sẵn sàng');
  }

  @override
  Future<DoctorProfile> updatePersonalInfo({
    required String fullName,
    required String email,
    required String phoneNumber,
    String? avatarURL,
  }) async {
    throw UnimplementedError('API chưa sẵn sàng');
  }

  @override
  Future<DoctorProfile> updateVerification({
    required String licenseNumber,
    required String specialty,
    required String workplace,
    required String evidenceFileURL,
  }) async {
    throw UnimplementedError('API chưa sẵn sàng');
  }

  @override
  Future<NotificationSettings> getNotificationSettings() async {
    throw UnimplementedError('API chưa sẵn sàng');
  }

  @override
  Future<NotificationSettings> updateNotificationSettings(
    NotificationSettings settings,
  ) async {
    throw UnimplementedError('API chưa sẵn sàng');
  }
}
