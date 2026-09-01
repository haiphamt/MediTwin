import '../entities/doctor_patient.dart';
import '../repositories/doctor_patients_repository.dart';

class GetDoctorPatientsUseCase {
  final DoctorPatientsRepository _repo;
  GetDoctorPatientsUseCase(this._repo);
  Future<List<DoctorPatient>> call() => _repo.getPatients();
}
