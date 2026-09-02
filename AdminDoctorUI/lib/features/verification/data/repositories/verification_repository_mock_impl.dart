import '../../domain/entities/verification.dart';
import '../../domain/repositories/verification_repository.dart';
import '../models/verification_model.dart';

class VerificationRepositoryMockImpl implements VerificationRepository {
  // Simulate an in-memory status
  static VerificationModel? _mockVerification;

  @override
  Future<Verification> submitVerification(
    String licenseNumber,
    String specialty,
    String workplace,
    String evidenceFileURL,
  ) async {
    await Future.delayed(const Duration(seconds: 2)); // Giả lập mạng

    // Tạo bản ghi pending
    _mockVerification = VerificationModel.fromJson({
      'VerificationID': 'verif_${DateTime.now().millisecondsSinceEpoch}',
      'UserID': 'doctor_1',
      'LicenseNumber': licenseNumber,
      'Specialty': specialty,
      'Workplace': workplace,
      'EvidenceFileURL': evidenceFileURL,
      'Status': 'pending', // Luôn chờ duyệt khi mới nộp
    });

    return _mockVerification!.toEntity();
  }

  @override
  Future<Verification> getStatus() async {
    await Future.delayed(const Duration(seconds: 1)); // Giả lập mạng

    // Nếu chưa nộp, trả về none
    if (_mockVerification == null) {
      return VerificationModel.fromJson({
        'VerificationID': '',
        'UserID': 'doctor_1',
        'Status': 'none',
      }).toEntity();
    }

    return _mockVerification!.toEntity();
  }
}
