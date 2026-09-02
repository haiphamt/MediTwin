import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/mock_medicine_repository.dart';
import '../../domain/models/medicine_model.dart';
import '../../domain/models/prescription_model.dart';
import '../../domain/models/cabinet_item_transaction.dart';
import '../../domain/repositories/medicine_repository.dart';

class MedicineListNotifier extends AsyncNotifier<List<MedicineModel>> {
  MedicineRepository get _repository => ref.read(medicineRepositoryProvider);

  @override
  FutureOr<List<MedicineModel>> build() async {
    return _repository.getMedicines();
  }

  Future<void> loadMedicines() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _repository.getMedicines());
    ref.read(prescriptionListProvider.notifier).loadPrescriptions();
  }

  Future<void> updateQuantity(String id, int delta) async {
    try {
      await _repository.updateQuantity(id, delta);
      ref.invalidate(medicineTransactionsProvider(id));
      // Optimistic update
      if (state.hasValue) {
        final List<MedicineModel> currentList = List.from(state.value!);
        final index = currentList.indexWhere((m) => m.id == id);
        if (index != -1) {
          final current = currentList[index];
          final newQuantity = (current.quantity ?? 0) + delta;
          currentList[index] = current.copyWith(
            quantity: newQuantity < 0 ? 0 : newQuantity,
          );
          state = AsyncData(currentList);
        }
      }
    } catch (e) {
      loadMedicines();
    }
  }

  Future<void> addMedicine(MedicineModel medicine) async {
    try {
      await _repository.addMedicine(medicine);
      ref.invalidate(medicineTransactionsProvider(medicine.id));
      if (state.hasValue) {
        state = AsyncData([...state.value!, medicine]);
      }
    } catch (e) {
      loadMedicines();
    }
  }

  Future<void> updateMedicine(MedicineModel medicine) async {
    try {
      await _repository.updateMedicine(medicine);
      ref.invalidate(medicineTransactionsProvider(medicine.id));
      if (state.hasValue) {
        final List<MedicineModel> currentList = List.from(state.value!);
        final index = currentList.indexWhere((m) => m.id == medicine.id);
        if (index != -1) {
          currentList[index] = medicine;
          state = AsyncData(currentList);
        }
      }
    } catch (e) {
      loadMedicines();
    }
  }

  Future<void> deleteMedicine(String id) async {
    try {
      await _repository.deleteMedicine(id);
      if (state.hasValue) {
        final List<MedicineModel> currentList = List.from(state.value!);
        currentList.removeWhere((m) => m.id == id);
        state = AsyncData(currentList);
      }
    } catch (e) {
      loadMedicines();
    }
  }
}

final medicineListProvider =
    AsyncNotifierProvider<MedicineListNotifier, List<MedicineModel>>(() {
      return MedicineListNotifier();
    });

class PrescriptionListNotifier extends AsyncNotifier<List<PrescriptionModel>> {
  MedicineRepository get _repository => ref.read(medicineRepositoryProvider);

  @override
  FutureOr<List<PrescriptionModel>> build() async {
    return _repository.getPrescriptions();
  }

  Future<void> loadPrescriptions() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _repository.getPrescriptions());
  }

  Future<void> addPrescription(PrescriptionModel prescription) async {
    try {
      await _repository.addPrescription(prescription);
      if (state.hasValue) {
        state = AsyncData([...state.value!, prescription]);
      }
      ref.read(medicineListProvider.notifier).loadMedicines();
    } catch (e) {
      loadPrescriptions();
    }
  }

  Future<void> deletePrescription(String id) async {
    try {
      await _repository.deletePrescription(id);
      if (state.hasValue) {
        final List<PrescriptionModel> currentList = List.from(state.value!);
        currentList.removeWhere((p) => p.id == id);
        state = AsyncData(currentList);
      }
      // Reload medicine list because prescription medicines were deleted
      ref.read(medicineListProvider.notifier).loadMedicines();
    } catch (e) {
      loadPrescriptions();
    }
  }

  Future<void> updatePrescriptionQuantity(String id, int delta) async {
    try {
      await _repository.updatePrescriptionQuantity(id, delta);
      if (state.hasValue) {
        final List<PrescriptionModel> currentList = List.from(state.value!);
        final index = currentList.indexWhere((p) => p.id == id);
        if (index != -1) {
          final current = currentList[index];
          currentList[index] = current.copyWith(
            quantity: (current.quantity + delta) < 1
                ? 1
                : (current.quantity + delta),
          );
          state = AsyncData(currentList);
        }
      }
      // Reload medicine list to sync child medicines stock
      ref.read(medicineListProvider.notifier).loadMedicines();
    } catch (e) {
      loadPrescriptions();
    }
  }
}

final prescriptionListProvider =
    AsyncNotifierProvider<PrescriptionListNotifier, List<PrescriptionModel>>(
      () {
        return PrescriptionListNotifier();
      },
    );

final medicineTransactionsProvider =
    FutureProvider.family<List<CabinetItemTransaction>, String>((
      ref,
      id,
    ) async {
      return ref.watch(medicineRepositoryProvider).getTransactions(id);
    });
