import '../../domain/entities/doctor_patient.dart';
import '../../domain/repositories/doctor_patients_repository.dart';
import '../datasources/doctor_patients_remote_datasource.dart';
import '../models/doctor_patient_model.dart';

class DoctorPatientsRepositoryImpl implements DoctorPatientsRepository {
  final DoctorPatientsRemoteDatasource _remote;
  DoctorPatientsRepositoryImpl(this._remote);

  @override
  Future<List<DoctorPatient>> getPatients() async {
    final list = await _remote.getPatients();
    return list.map((j) {
      final m = DoctorPatientModel.fromJson(j);
      return DoctorPatient(
        id: m.id,
        name: m.name,
        email: m.email,
        age: m.age,
        gender: m.gender,
        lastVisit: m.lastVisit,
      );
    }).toList();
  }

  @override
  Future<DoctorPatient> getPatientDetail(String id) async {
    final list = await getPatients();
    return list.firstWhere((p) => p.id == id);
  }
}
