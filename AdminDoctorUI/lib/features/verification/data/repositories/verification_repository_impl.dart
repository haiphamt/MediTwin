import '../../domain/entities/verification.dart';
import '../../domain/repositories/verification_repository.dart';

// TODO: chưa test với backend thật
class VerificationRepositoryImpl implements VerificationRepository {
  // TODO: Inject Dio/Http client here when backend is ready
  VerificationRepositoryImpl();

  @override
  Future<Verification> submitVerification(
    String licenseNumber,
    String specialty,
    String workplace,
    String evidenceFileURL,
  ) async {
    // throw UnimplementedError('API thật chưa sẵn sàng');
    // Code API mẫu:
    // final response = await dio.post(ApiEndpoints.verificationSubmit, data: {
    //   'LicenseNumber': licenseNumber,
    //   'Specialty': specialty,
    //   'Workplace': workplace,
    //   'EvidenceFileURL': evidenceFileURL,
    // });
    // return VerificationModel.fromJson(response.data['data']).toEntity();
    throw UnimplementedError();
  }

  @override
  Future<Verification> getStatus() async {
    // throw UnimplementedError('API thật chưa sẵn sàng');
    // Code API mẫu:
    // final response = await dio.get(ApiEndpoints.verificationStatus);
    // return VerificationModel.fromJson(response.data['data']).toEntity();
    throw UnimplementedError();
  }
}
