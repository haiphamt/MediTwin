import '../entities/verification.dart';
import '../repositories/verification_repository.dart';

class CheckVerificationStatusUseCase {
  final VerificationRepository _repo;
  CheckVerificationStatusUseCase(this._repo);
  Future<Verification> call() => _repo.getStatus();
}
