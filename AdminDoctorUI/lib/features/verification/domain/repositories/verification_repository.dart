import '../entities/verification.dart';

abstract class VerificationRepository {
  Future<Verification> submitVerification(
    String licenseNumber,
    String specialty,
    String workplace,
    String evidenceFileURL,
  );
  Future<Verification> getStatus();
}
