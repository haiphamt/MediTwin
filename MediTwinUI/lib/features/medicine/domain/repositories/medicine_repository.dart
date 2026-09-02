import '../models/medicine_model.dart';
import '../models/prescription_model.dart';
import '../models/cabinet_item_transaction.dart';

abstract class MedicineRepository {
  Future<List<MedicineModel>> getMedicines();
  Future<List<PrescriptionModel>> getPrescriptions();
  Future<void> addMedicine(MedicineModel medicine);
  Future<void> updateMedicine(MedicineModel medicine);
  Future<void> updateQuantity(String id, int delta);
  Future<void> deleteMedicine(String id);
  Future<void> addPrescription(PrescriptionModel prescription);
  Future<void> deletePrescription(String id);
  Future<void> updatePrescriptionQuantity(String id, int delta);
  Future<List<CabinetItemTransaction>> getTransactions(String medicineId);
  Future<void> addTransaction(CabinetItemTransaction tx);
}
