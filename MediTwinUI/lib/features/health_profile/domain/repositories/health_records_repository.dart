import '../models/vaccine_model.dart';
import '../models/lab_result_model.dart';

abstract class HealthRecordsRepository {
  Future<List<VaccineModel>> getVaccines();
  Future<void> addVaccine(VaccineModel vaccine);
  Future<void> deleteVaccine(String id);

  Future<List<LabResultModel>> getLabResults();
  Future<void> addLabResult(LabResultModel result);
  Future<void> deleteLabResult(String id);
}
