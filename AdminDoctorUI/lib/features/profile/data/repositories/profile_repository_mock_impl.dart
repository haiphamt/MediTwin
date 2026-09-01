import '../../../../shared/enums/verification_status.dart';
import '../../domain/entities/profile_entities.dart';
import '../../domain/repositories/profile_repository.dart';

class ProfileRepositoryMockImpl implements ProfileRepository {
  final String currentUserID;

  static DoctorProfile? _mockProfile;
  static NotificationSettings _mockSettings = const NotificationSettings();

  ProfileRepositoryMockImpl({required this.currentUserID}) {
    _mockProfile ??= DoctorProfile(
      userID: currentUserID,
      fullName: 'Nguyễn Văn Test',
      email: 'doctor@meditwin.com',
      phoneNumber: '0987654321',
      avatarURL: 'https://i.pravatar.cc/150?u=$currentUserID',
      licenseNumber: 'CCHN-123456',
      specialty: 'Bác sĩ Đa khoa',
      workplace: 'Bệnh viện Chợ Rẫy',
      evidenceFileURL: 'https://example.com/certificate.pdf',
      status: VerificationStatus.approved,
    );
  }

  @override
  Future<DoctorProfile> getDoctorProfile() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _mockProfile!;
  }

  @override
  Future<DoctorProfile> updatePersonalInfo({
    required String fullName,
    required String email,
    required String phoneNumber,
    String? avatarURL,
  }) async {
    await Future.delayed(const Duration(milliseconds: 800));
    _mockProfile = _mockProfile!.copyWith(
      fullName: fullName,
      email: email,
      phoneNumber: phoneNumber,
      avatarURL: avatarURL,
    );
    return _mockProfile!;
  }

  @override
  Future<DoctorProfile> updateVerification({
    required String licenseNumber,
    required String specialty,
    required String workplace,
    required String evidenceFileURL,
  }) async {
    await Future.delayed(const Duration(milliseconds: 1000));
    _mockProfile = _mockProfile!.copyWith(
      licenseNumber: licenseNumber,
      specialty: specialty,
      workplace: workplace,
      evidenceFileURL: evidenceFileURL,
      status: VerificationStatus.pending,
    );
    return _mockProfile!;
  }

  @override
  Future<NotificationSettings> getNotificationSettings() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _mockSettings;
  }

  @override
  Future<NotificationSettings> updateNotificationSettings(
    NotificationSettings settings,
  ) async {
    await Future.delayed(const Duration(milliseconds: 300));
    _mockSettings = settings;
    return _mockSettings;
  }
}
