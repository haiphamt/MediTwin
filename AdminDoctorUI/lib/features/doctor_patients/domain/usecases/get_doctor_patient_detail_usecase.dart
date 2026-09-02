import '../entities/doctor_patient.dart';
import '../repositories/doctor_patients_repository.dart';

class GetDoctorPatientDetailUseCase {
  final DoctorPatientsRepository _repo;
  GetDoctorPatientDetailUseCase(this._repo);
  Future<DoctorPatient> call(String id) => _repo.getPatientDetail(id);
}
