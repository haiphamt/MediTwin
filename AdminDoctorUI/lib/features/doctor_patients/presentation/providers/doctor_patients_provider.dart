import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/doctor_patients_remote_datasource.dart';
import '../../data/repositories/doctor_patients_repository_impl.dart';
import '../../domain/entities/doctor_patient.dart';
import '../../domain/repositories/doctor_patients_repository.dart';

final doctorPatientsRepoProvider = Provider<DoctorPatientsRepository>(
  (ref) => DoctorPatientsRepositoryImpl(DoctorPatientsRemoteDatasource()),
);

final doctorPatientsProvider = FutureProvider<List<DoctorPatient>>((ref) async {
  return ref.read(doctorPatientsRepoProvider).getPatients();
});
