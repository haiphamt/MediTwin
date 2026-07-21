import '../models/medicine_model.dart';
import '../models/prescription_model.dart';

abstract class MedicineRepository {
  Future<List<MedicineModel>> getMedicines();
  Future<List<PrescriptionModel>> getPrescriptions();
  Future<void> addMedicine(MedicineModel medicine);
  Future<void> updateQuantity(String id, int delta);
  Future<void> deleteMedicine(String id);
}
