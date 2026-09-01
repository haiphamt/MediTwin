import '../entities/doctor_patient.dart';

abstract class DoctorPatientsRepository {
  Future<List<DoctorPatient>> getPatients();
  Future<DoctorPatient> getPatientDetail(String id);
}
