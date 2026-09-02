import '../entities/profile_entities.dart';

abstract class ProfileRepository {
  Future<DoctorProfile> getDoctorProfile();
  Future<DoctorProfile> updatePersonalInfo({
    required String fullName,
    required String email,
    required String phoneNumber,
    String? avatarURL,
  });
  Future<DoctorProfile> updateVerification({
    required String licenseNumber,
    required String specialty,
    required String workplace,
    required String evidenceFileURL,
  });
  Future<NotificationSettings> getNotificationSettings();
  Future<NotificationSettings> updateNotificationSettings(
    NotificationSettings settings,
  );
}
