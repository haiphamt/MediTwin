import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/medicine_model.dart';
import '../../domain/models/prescription_model.dart';
import '../../domain/models/cabinet_item_transaction.dart';
import '../../domain/repositories/medicine_repository.dart';
import 'local_medicine_repository.dart';
import 'remote_medicine_repository.dart';
import '../../../../core/providers/user_provider.dart';

class MockMedicineRepositoryImpl implements MedicineRepository {
  final List<MedicineModel> _mockData = [
    MedicineModel(
      id: '1',
      name: 'Panadol Extra',
      type: MedicineType.otc,
      quantity: 24,
      unit: 'Viên',
      dosage: '1',
      frequency: 'Khi đau',
      shape: MedicineShape.pill,
      reminderTimes: ['08:00', '20:00'],
    ),
    MedicineModel(
      id: '2',
      name: 'Amoxicillin 500mg',
      type: MedicineType.prescription,
      prescriptionId: 'Rx-12345',
      quantity: 14,
      unit: 'Viên',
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
      unit: 'Viên',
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
      unit: 'Gói',
      dosage: '1',
      frequency: 'Khi cần',
      shape: MedicineShape.other,
    ),
    MedicineModel(
      id: '6',
      name: 'Băng gạc cá nhân',
      type: MedicineType.otc,
      familyId: 'f1',
      quantity: 20,
      unit: 'Miếng',
      shape: MedicineShape.other,
    ),
    // Family f1 (Gia đình Nguyễn) Additional prescription medicines
    MedicineModel(
      id: 'f1_m1',
      name: 'Decolgen',
      type: MedicineType.prescription,
      prescriptionId: 'Rx-99999',
      familyId: 'f1',
      quantity: 10,
      unit: 'Viên',
      dosage: '1',
      frequency: '2',
      duration: 5,
      shape: MedicineShape.pill,
      mealTiming: MealTiming.after,
      reminderTimes: ['08:00', '20:00'],
    ),
    MedicineModel(
      id: 'f1_m2',
      name: 'Paracetamol 500mg',
      type: MedicineType.prescription,
      prescriptionId: 'Rx-99999',
      familyId: 'f1',
      quantity: 20,
      unit: 'Viên',
      dosage: '1',
      frequency: '3',
      duration: 5,
      shape: MedicineShape.pill,
      mealTiming: MealTiming.after,
      reminderTimes: ['08:00', '13:00', '20:00'],
    ),
    // Family f2 (Gia đình Nhà ngoại)
    MedicineModel(
      id: 'f2_m1',
      name: 'Amlodipine 5mg',
      type: MedicineType.prescription,
      prescriptionId: 'Rx-56789',
      familyId: 'f2',
      quantity: 30,
      unit: 'Viên',
      dosage: '1',
      frequency: '1',
      duration: 30,
      shape: MedicineShape.pill,
      mealTiming: MealTiming.before,
      reminderTimes: ['07:00'],
    ),
    MedicineModel(
      id: 'f2_m2',
      name: 'Vitamin C 500mg',
      type: MedicineType.otc,
      familyId: 'f2',
      quantity: 100,
      unit: 'Viên sủi',
      dosage: '1',
      frequency: '1',
      shape: MedicineShape.pill,
      reminderTimes: ['09:00'],
    ),
    // Family f3 (Gia đình Ông bà)
    MedicineModel(
      id: 'f3_m1',
      name: 'Glucosamine 500mg',
      type: MedicineType.prescription,
      prescriptionId: 'Rx-11223',
      familyId: 'f3',
      quantity: 60,
      unit: 'Viên',
      dosage: '1',
      frequency: '2',
      duration: 30,
      shape: MedicineShape.capsule,
      mealTiming: MealTiming.after,
      reminderTimes: ['08:00', '18:00'],
    ),
    MedicineModel(
      id: 'f3_m2',
      name: 'Dầu gió Trường Sơn',
      type: MedicineType.otc,
      familyId: 'f3',
      quantity: 2,
      unit: 'Chai',
      dosage: 'Thoa ngoài da',
      frequency: 'Khi đau nhức',
      shape: MedicineShape.liquid,
    ),
    MedicineModel(
      id: 'b_m1',
      name: 'Esomeprazole 40mg',
      type: MedicineType.prescription,
      prescriptionId: 'Rx-B-1',
      quantity: 14,
      unit: 'Viên',
      dosage: '1',
      frequency: '1',
      duration: 14,
      shape: MedicineShape.capsule,
      mealTiming: MealTiming.before,
      reminderTimes: ['06:30'],
      ownerName: 'Trần Thị B',
    ),
    MedicineModel(
      id: 'b_m2',
      name: 'Phosphalugel',
      type: MedicineType.prescription,
      prescriptionId: 'Rx-B-1',
      quantity: 20,
      unit: 'Gói',
      dosage: '1',
      frequency: '2',
      duration: 10,
      shape: MedicineShape.liquid,
      mealTiming: MealTiming.after,
      reminderTimes: ['10:00', '21:00'],
      ownerName: 'Trần Thị B',
    ),
    MedicineModel(
      id: 'b_m3',
      name: 'Gaviscon',
      type: MedicineType.otc,
      quantity: 12,
      unit: 'Gói',
      dosage: '1',
      frequency: 'Khi cần',
      shape: MedicineShape.liquid,
      reminderTimes: [],
      ownerName: 'Trần Thị B',
    ),
  ];

  final List<CabinetItemTransaction> _mockTransactions = [
    // ── Thuốc cá nhân: Panadol Extra (id: '1') ──
    CabinetItemTransaction(
      id: 'tx1',
      medicineId: '1',
      userName: 'Nguyễn Văn A',
      type: 'add',
      quantityDelta: 24,
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
      notes: 'Thêm thuốc mới vào tủ',
    ),
    CabinetItemTransaction(
      id: 'tx2',
      medicineId: '1',
      userName: 'Nguyễn Văn A',
      type: 'consume',
      quantityDelta: -2,
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      notes: 'Uống thuốc định kỳ giảm đau',
    ),

    // ── Thuốc kê đơn: Amoxicillin 500mg (id: '2' - Đơn Viêm họng cấp) ──
    CabinetItemTransaction(
      id: 'tx_amox_1',
      medicineId: '2',
      userName: 'Nguyễn Văn A',
      type: 'consume',
      quantityDelta: -1,
      createdAt: DateTime.now().subtract(const Duration(hours: 3)),
      notes: 'Đã uống 1 viên sau ăn sáng',
    ),
    CabinetItemTransaction(
      id: 'tx_amox_2',
      medicineId: '2',
      userName: 'Nguyễn Văn A',
      type: 'consume',
      quantityDelta: -1,
      createdAt: DateTime.now().subtract(const Duration(hours: 15)),
      notes: 'Đã uống 1 viên sau ăn tối',
    ),

    // ── Thuốc kê đơn: Alpha Choay (id: '3' - Đơn Viêm họng cấp) ──
    CabinetItemTransaction(
      id: 'tx_alpha_1',
      medicineId: '3',
      userName: 'Nguyễn Văn A',
      type: 'consume',
      quantityDelta: -2,
      createdAt: DateTime.now().subtract(const Duration(hours: 3)),
      notes: 'Đã uống 2 viên sau ăn sáng',
    ),
    CabinetItemTransaction(
      id: 'tx_alpha_2',
      medicineId: '3',
      userName: 'Nguyễn Văn A',
      type: 'consume',
      quantityDelta: -2,
      createdAt: DateTime.now().subtract(const Duration(hours: 15)),
      notes: 'Đã uống 2 viên sau ăn tối',
    ),

    // ── Thuốc tủ gia đình: Oresol (id: '5' - familyId: 'f1') ──
    CabinetItemTransaction(
      id: 'tx3',
      medicineId: '5',
      userName: 'Mẹ (Trần Thị B)',
      type: 'add',
      quantityDelta: 10,
      createdAt: DateTime.now().subtract(const Duration(days: 5)),
      notes: 'Bổ sung 10 gói Oresol vào tủ thuốc gia đình',
    ),
    CabinetItemTransaction(
      id: 'tx_oresol_c1',
      medicineId: '5',
      userName: 'Bé Na (Nguyễn Mai Anh)',
      type: 'consume',
      quantityDelta: -1,
      createdAt: DateTime.now().subtract(const Duration(hours: 4)),
      notes: 'Pha 1 gói với 200ml nước đun sôi để nguội bù nước',
    ),
    CabinetItemTransaction(
      id: 'tx_oresol_c2',
      medicineId: '5',
      userName: 'Bố (Nguyễn Văn A)',
      type: 'consume',
      quantityDelta: -1,
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
      notes: 'Uống 1 gói sau khi vận động thể thao',
    ),

    // ── Thuốc tủ gia đình: Băng gạc cá nhân (id: '6' - familyId: 'f1') ──
    CabinetItemTransaction(
      id: 'tx_bang_1',
      medicineId: '6',
      userName: 'Mẹ (Trần Thị B)',
      type: 'add',
      quantityDelta: 20,
      createdAt: DateTime.now().subtract(const Duration(days: 7)),
      notes: 'Bổ sung hộp 20 miếng băng gạc cá nhân',
    ),
    CabinetItemTransaction(
      id: 'tx_bang_2',
      medicineId: '6',
      userName: 'Bố (Nguyễn Văn A)',
      type: 'consume',
      quantityDelta: -1,
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      notes: 'Dùng 1 miếng băng vết trầy xước ngón tay',
    ),

    // ── Đơn thuốc gia đình Rx-99999: Decolgen (id: 'f1_m1' - familyId: 'f1') ──
    CabinetItemTransaction(
      id: 'tx_decol_1',
      medicineId: 'f1_m1',
      userName: 'Bố (Nguyễn Văn A)',
      type: 'consume',
      quantityDelta: -1,
      createdAt: DateTime.now().subtract(const Duration(hours: 3)),
      notes: 'Đã uống 1 viên sau ăn sáng theo đơn BS Tuấn',
    ),
    CabinetItemTransaction(
      id: 'tx_decol_2',
      medicineId: 'f1_m1',
      userName: 'Mẹ (Trần Thị B)',
      type: 'consume',
      quantityDelta: -1,
      createdAt: DateTime.now().subtract(const Duration(hours: 14)),
      notes: 'Đã uống 1 viên cữ tối giảm nghẹt mũi',
    ),
    CabinetItemTransaction(
      id: 'tx_decol_add',
      medicineId: 'f1_m1',
      userName: 'Bố (Nguyễn Văn A)',
      type: 'add',
      quantityDelta: 10,
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
      notes: 'Thêm 10 viên từ đơn thuốc Cảm cúm mùa',
    ),

    // ── Đơn thuốc gia đình Rx-99999: Paracetamol 500mg (id: 'f1_m2' - familyId: 'f1') ──
    CabinetItemTransaction(
      id: 'tx_para_1',
      medicineId: 'f1_m2',
      userName: 'Bố (Nguyễn Văn A)',
      type: 'consume',
      quantityDelta: -1,
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      notes: 'Đã uống 1 viên cữ trưa hạ sốt',
    ),
    CabinetItemTransaction(
      id: 'tx_para_2',
      medicineId: 'f1_m2',
      userName: 'Mẹ (Trần Thị B)',
      type: 'consume',
      quantityDelta: -1,
      createdAt: DateTime.now().subtract(const Duration(hours: 7)),
      notes: 'Đã uống 1 viên sau ăn sáng',
    ),
    CabinetItemTransaction(
      id: 'tx_para_add',
      medicineId: 'f1_m2',
      userName: 'Mẹ (Trần Thị B)',
      type: 'add',
      quantityDelta: 20,
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
      notes: 'Thêm 20 viên từ đơn thuốc Cảm cúm mùa',
    ),

    // ── Gia đình f2: Amlodipine 5mg (id: 'f2_m1' - Rx-56789 Tăng huyết áp) ──
    CabinetItemTransaction(
      id: 'tx_amlo_1',
      medicineId: 'f2_m1',
      userName: 'Ông ngoại (Nguyễn Văn C)',
      type: 'consume',
      quantityDelta: -1,
      createdAt: DateTime.now().subtract(const Duration(hours: 4)),
      notes: 'Đã uống 1 viên trước ăn sáng 30 phút theo đơn BS Hùng',
    ),
    CabinetItemTransaction(
      id: 'tx_amlo_2',
      medicineId: 'f2_m1',
      userName: 'Ông ngoại (Nguyễn Văn C)',
      type: 'consume',
      quantityDelta: -1,
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      notes: 'Đã uống 1 viên trước ăn sáng',
    ),
    CabinetItemTransaction(
      id: 'tx_amlo_add',
      medicineId: 'f2_m1',
      userName: 'Mẹ (Trần Thị B)',
      type: 'add',
      quantityDelta: 30,
      createdAt: DateTime.now().subtract(const Duration(days: 5)),
      notes: 'Thêm 30 viên theo đơn điều trị Tăng huyết áp',
    ),

    // ── Gia đình f2: Vitamin C 500mg (id: 'f2_m2') ──
    CabinetItemTransaction(
      id: 'tx_vitc_1',
      medicineId: 'f2_m2',
      userName: 'Bà ngoại (Lê Thị D)',
      type: 'consume',
      quantityDelta: -1,
      createdAt: DateTime.now().subtract(const Duration(hours: 5)),
      notes: 'Hòa tan 1 viên sủi với 150ml nước sau ăn sáng',
    ),
    CabinetItemTransaction(
      id: 'tx_vitc_2',
      medicineId: 'f2_m2',
      userName: 'Bà ngoại (Lê Thị D)',
      type: 'consume',
      quantityDelta: -1,
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      notes: 'Uống 1 viên sủi bổ sung vitamin C',
    ),

    // ── Gia đình f3: Glucosamine 500mg (id: 'f3_m1' - Rx-11223) ──
    CabinetItemTransaction(
      id: 'tx_gluco_1',
      medicineId: 'f3_m1',
      userName: 'Bà nội (Vũ Thị E)',
      type: 'consume',
      quantityDelta: -1,
      createdAt: DateTime.now().subtract(const Duration(hours: 3)),
      notes: 'Đã uống 1 viên sau ăn sáng theo đơn khớp',
    ),
    CabinetItemTransaction(
      id: 'tx_gluco_2',
      medicineId: 'f3_m1',
      userName: 'Bà nội (Vũ Thị E)',
      type: 'consume',
      quantityDelta: -1,
      createdAt: DateTime.now().subtract(const Duration(hours: 15)),
      notes: 'Đã uống 1 viên sau ăn tối',
    ),

    // ── Thuốc của Trần Thị B: Esomeprazole 40mg (id: 'b_m1' - Rx-B-1) ──
    CabinetItemTransaction(
      id: 'tx_eso_1',
      medicineId: 'b_m1',
      userName: 'Trần Thị B',
      type: 'consume',
      quantityDelta: -1,
      createdAt: DateTime.now().subtract(const Duration(hours: 4)),
      notes: 'Đã uống 1 viên trước ăn sáng theo chỉ định BS Khánh',
    ),

    // ── Thuốc của Trần Thị B: Phosphalugel (id: 'b_m2' - Rx-B-1) ──
    CabinetItemTransaction(
      id: 'tx_phos_1',
      medicineId: 'b_m2',
      userName: 'Trần Thị B',
      type: 'consume',
      quantityDelta: -1,
      createdAt: DateTime.now().subtract(const Duration(hours: 6)),
      notes: 'Đã uống 1 gói khi có cảm giác đau dạ dày',
    ),
  ];

  final List<PrescriptionModel> _mockPrescriptions = [
    PrescriptionModel(
      id: 'Rx-12345',
      title: 'Viêm họng cấp',
      doctorName: 'BS. Trần Văn A',
      date: DateTime.now().subtract(const Duration(days: 2)),
      diagnosis: 'Viêm họng cấp',
      medicines: [],
    ),
    PrescriptionModel(
      id: 'Rx-99999',
      title: 'Cảm cúm mùa',
      doctorName: 'BS. Mai Anh Tuấn',
      date: DateTime.now().subtract(const Duration(days: 1)),
      diagnosis: 'Cảm cúm mùa',
      medicines: [],
    ),
    PrescriptionModel(
      id: 'Rx-56789',
      title: 'Điều trị Tăng huyết áp',
      doctorName: 'BS. Nguyễn Văn Hùng',
      date: DateTime.now().subtract(const Duration(days: 5)),
      diagnosis: 'Tăng huyết áp vô căn',
      medicines: [],
    ),
    PrescriptionModel(
      id: 'Rx-11223',
      title: 'Thoái hóa khớp gối',
      doctorName: 'BS. Lê Thị Mai',
      date: DateTime.now().subtract(const Duration(days: 10)),
      diagnosis: 'Thoái hóa khớp gối',
      medicines: [],
    ),
    PrescriptionModel(
      id: 'Rx-B-1',
      title: 'Điều trị viêm loét dạ dày',
      doctorName: 'BS. Phạm Gia Khánh',
      date: DateTime.now().subtract(const Duration(days: 3)),
      diagnosis: 'Viêm loét dạ dày',
      medicines: [],
      ownerName: 'Trần Thị B',
    ),
  ];

  @override
  Future<List<MedicineModel>> getMedicines() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return List.from(_mockData);
  }

  @override
  Future<List<PrescriptionModel>> getPrescriptions() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _mockPrescriptions.map((p) {
      final meds = _mockData.where((m) => m.prescriptionId == p.id).toList();
      return p.copyWith(medicines: meds);
    }).toList();
  }

  @override
  Future<void> addMedicine(MedicineModel medicine) async {
    await Future.delayed(const Duration(milliseconds: 200));
    _mockData.add(medicine);

    // Log transaction
    _mockTransactions.add(
      CabinetItemTransaction(
        id: 'tx_${DateTime.now().millisecondsSinceEpoch}',
        medicineId: medicine.id,
        userName: 'Nguyễn Văn A',
        type: 'add',
        quantityDelta: medicine.quantity ?? 0,
        createdAt: DateTime.now(),
        notes: 'Thêm thuốc mới vào tủ',
      ),
    );
  }

  @override
  Future<void> updateMedicine(MedicineModel medicine) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final index = _mockData.indexWhere((m) => m.id == medicine.id);
    if (index != -1) {
      final prev = _mockData[index];
      _mockData[index] = medicine;

      final delta = (medicine.quantity ?? 0) - (prev.quantity ?? 0);
      if (delta != 0) {
        _mockTransactions.add(
          CabinetItemTransaction(
            id: 'tx_${DateTime.now().millisecondsSinceEpoch}',
            medicineId: medicine.id,
            userName: 'Nguyễn Văn A',
            type: delta > 0 ? 'refill' : 'consume',
            quantityDelta: delta,
            createdAt: DateTime.now(),
            notes: 'Chỉnh sửa thông tin thuốc',
          ),
        );
      }
    }
  }

  @override
  Future<void> updateQuantity(String id, int delta) async {
    await Future.delayed(const Duration(milliseconds: 100));
    final index = _mockData.indexWhere((m) => m.id == id);
    if (index != -1) {
      final current = _mockData[index];
      final newQuantity = (current.quantity ?? 0) + delta;
      _mockData[index] = current.copyWith(
        quantity: newQuantity < 0 ? 0 : newQuantity,
      );

      _mockTransactions.add(
        CabinetItemTransaction(
          id: 'tx_${DateTime.now().millisecondsSinceEpoch}',
          medicineId: id,
          userName: current.familyId != null ? 'Trần Thị B' : 'Nguyễn Văn A',
          type: delta > 0 ? 'refill' : 'consume',
          quantityDelta: delta,
          createdAt: DateTime.now(),
          notes: delta > 0 ? 'Bổ sung thêm thuốc' : 'Đã sử dụng thuốc',
        ),
      );
    }
  }

  @override
  Future<void> deleteMedicine(String id) async {
    await Future.delayed(const Duration(milliseconds: 200));
    _mockData.removeWhere((m) => m.id == id);
    _mockTransactions.removeWhere((tx) => tx.medicineId == id);
  }

  @override
  Future<void> addPrescription(PrescriptionModel prescription) async {
    await Future.delayed(const Duration(milliseconds: 200));
    _mockPrescriptions.add(prescription);
    for (final med in prescription.medicines) {
      final newMed = med.copyWith(prescriptionId: prescription.id);
      _mockData.add(newMed);

      _mockTransactions.add(
        CabinetItemTransaction(
          id: 'tx_${DateTime.now().millisecondsSinceEpoch}',
          medicineId: newMed.id,
          userName: 'Nguyễn Văn A',
          type: 'add',
          quantityDelta: newMed.quantity ?? 0,
          createdAt: DateTime.now(),
          notes: 'Thêm theo đơn thuốc: ${prescription.diagnosis}',
        ),
      );
    }
  }

  @override
  Future<void> deletePrescription(String id) async {
    await Future.delayed(const Duration(milliseconds: 200));

    // Find medicines belonging to this prescription to remove their transactions
    final medsToRemove = _mockData
        .where((m) => m.prescriptionId == id)
        .map((m) => m.id)
        .toList();
    _mockTransactions.removeWhere((tx) => medsToRemove.contains(tx.medicineId));

    // Remove the medicines
    _mockData.removeWhere((m) => m.prescriptionId == id);

    // Remove the prescription
    _mockPrescriptions.removeWhere((p) => p.id == id);
  }

  int _parseDosage(String? dosageStr) {
    if (dosageStr == null || dosageStr.trim().isEmpty) return 1;
    final cleanStr = dosageStr.replaceAll(RegExp(r'[^0-9.]'), '');
    final parsed = double.tryParse(cleanStr);
    if (parsed != null) {
      return parsed.round();
    }
    return 1;
  }

  @override
  Future<void> updatePrescriptionQuantity(String id, int delta) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final index = _mockPrescriptions.indexWhere((p) => p.id == id);
    if (index != -1) {
      final p = _mockPrescriptions[index];
      final currentPrescriptionQty = p.quantity;
      final newPrescriptionQty = currentPrescriptionQty + delta;
      if (newPrescriptionQty >= 1) {
        _mockPrescriptions[index] = p.copyWith(quantity: newPrescriptionQty);

        // Update each medicine inside this prescription by its dosage
        for (final med
            in _mockData.where((m) => m.prescriptionId == id).toList()) {
          final medIndex = _mockData.indexWhere((m) => m.id == med.id);
          if (medIndex != -1) {
            final currentMed = _mockData[medIndex];
            final dosageValue = _parseDosage(currentMed.dosage);
            final newMedQty = (currentMed.quantity ?? 0) + delta * dosageValue;

            _mockData[medIndex] = currentMed.copyWith(
              quantity: newMedQty < 0 ? 0 : newMedQty,
            );
          }
        }
      }
    }
  }

  @override
  Future<List<CabinetItemTransaction>> getTransactions(
    String medicineId,
  ) async {
    await Future.delayed(const Duration(milliseconds: 100));
    return _mockTransactions.where((tx) => tx.medicineId == medicineId).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<void> addTransaction(CabinetItemTransaction tx) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _mockTransactions.add(tx);
  }
}

final medicineRepositoryProvider = Provider<MedicineRepository>((ref) {
  final user = ref.watch(userProvider);
  if (user == null && kReleaseMode) {
    throw StateError('Vui lòng đăng nhập để mở tủ thuốc');
  }
  if (kIsWeb) {
    if (user != null) {
      return RemoteMedicineRepository(
        userId: user.id,
        displayName: user.fullName,
        serverProfileId: user.profileId,
      );
    }
    return MockMedicineRepositoryImpl();
  }
  if (user == null) throw StateError('Vui lòng đăng nhập để mở tủ thuốc');
  return LocalMedicineRepository(
    userId: user.id,
    displayName: user.fullName,
    serverProfileId: user.profileId,
  );
});
