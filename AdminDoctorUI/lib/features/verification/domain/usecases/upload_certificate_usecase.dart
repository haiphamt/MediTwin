import '../repositories/verification_repository.dart';

class UploadCertificateUseCase {
  final VerificationRepository _repo;
  UploadCertificateUseCase(this._repo);
  Future<void> call(
    String licenseNumber,
    String specialty,
    String workplace,
    String evidenceFileURL,
  ) async {
    return _repo
        .submitVerification(
          licenseNumber,
          specialty,
          workplace,
          evidenceFileURL,
        )
        .then((_) => null);
  }
}
