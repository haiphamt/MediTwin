import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/medicine_model.dart';
import '../../domain/models/prescription_model.dart';
import '../../domain/repositories/medicine_repository.dart';

class MockMedicineRepositoryImpl implements MedicineRepository {
  final List<MedicineModel> _mockData = [
    MedicineModel(
      id: '1',
      name: 'Panadol Extra',
      type: MedicineType.otc,
      quantity: 24,
      unit: 'ViÃªn',
      dosage: '1',
      frequency: 'Khi Ä‘au',
      shape: MedicineShape.pill,
      reminderTimes: ['08:00', '20:00'],
    ),
    MedicineModel(
      id: '2',
      name: 'Amoxicillin 500mg',
      type: MedicineType.prescription,
      prescriptionId: 'Rx-12345',
      quantity: 14,
      unit: 'ViÃªn',
      dosage: '1',
      frequency: '2',
      duration: 7,
      shape: MedicineShape.capsule,
      mealTiming: MealTiming.after,
      reminderTimes: ['08:00', '20:00'],
    ),
    MedicineModel(
      id: '3',
      name: 'Alpha Choay',
      type: MedicineType.prescription,
      prescriptionId: 'Rx-12345',
      quantity: 28,
      unit: 'ViÃªn',
      dosage: '2',
      frequency: '2',
      duration: 7,
      shape: MedicineShape.pill,
      mealTiming: MealTiming.after,
      reminderTimes: ['08:00', '20:00'],
    ),
    MedicineModel(
      id: '4',
      name: 'Siro Ho Prospan',
      type: MedicineType.otc,
      quantity: 1,
      unit: 'Chai 100ml',
      dosage: '5ml',
      frequency: '3',
      shape: MedicineShape.liquid,
      mealTiming: MealTiming.after,
      reminderTimes: ['08:00', '13:00', '20:00'],
    ),
    // Family medicine
    MedicineModel(
      id: '5',
      name: 'Oresol',
      type: MedicineType.otc,
      familyId: 'f1',
      quantity: 10,
      unit: 'GÃ³i',
      dosage: '1',
      frequency: 'Khi cáº§n',
      shape: MedicineShape.other,
    ),
    MedicineModel(
      id: '6',
      name: 'BÄƒng gáº¡c cÃ¡ nhÃ¢n',
      type: MedicineType.otc,
      familyId: 'f1',
      quantity: 20,
      unit: 'Miáº¿ng',
      shape: MedicineShape.other,
    ),
  ];

  final List<PrescriptionModel> _mockPrescriptions = [
    PrescriptionModel(
      id: 'Rx-12345',
      doctorName: 'BS. Tráº§n VÄƒn A',
      date: DateTime.now().subtract(const Duration(days: 2)),
      diagnosis: 'ViÃªm há»ng cáº¥p',
      medicines: [], // We will populate this from _mockData dynamically or leave empty if provider handles it
    ),
  ];

  @override
  Future<List<MedicineModel>> getMedicines() async {
    await Future.delayed(const Duration(seconds: 1)); // Simulate network delay
    return List.unmodifiable(_mockData);
  }

  @override
  Future<List<PrescriptionModel>> getPrescriptions() async {
    await Future.delayed(const Duration(seconds: 1));
    // Populate medicines for each prescription from _mockData
    return _mockPrescriptions.map((p) {
      final meds = _mockData.where((m) => m.prescriptionId == p.id).toList();
      return p.copyWith(medicines: meds);
    }).toList();
  }

  @override
  Future<void> addMedicine(MedicineModel medicine) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _mockData.add(medicine);
  }

  @override
  Future<void> updateQuantity(String id, int delta) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final index = _mockData.indexWhere((m) => m.id == id);
    if (index != -1) {
      final current = _mockData[index];
      final newQuantity = (current.quantity ?? 0) + delta;
      _mockData[index] = current.copyWith(
        quantity: newQuantity < 0 ? 0 : newQuantity,
      );
    }
  }

  @override
  Future<void> deleteMedicine(String id) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _mockData.removeWhere((m) => m.id == id);
  }
}

final medicineRepositoryProvider = Provider<MedicineRepository>((ref) {
  return MockMedicineRepositoryImpl();
});
