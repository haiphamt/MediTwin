import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/mock_medicine_repository.dart';
import '../../domain/models/medicine_model.dart';
import '../../domain/models/prescription_model.dart';
import '../../domain/repositories/medicine_repository.dart';

class MedicineListNotifier extends AsyncNotifier<List<MedicineModel>> {
  MedicineRepository get _repository => ref.read(medicineRepositoryProvider);

  @override
  Future<List<MedicineModel>> build() async {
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
}

final medicineListProvider = AsyncNotifierProvider<MedicineListNotifier, List<MedicineModel>>(() {
  return MedicineListNotifier();
});

class PrescriptionListNotifier extends AsyncNotifier<List<PrescriptionModel>> {
  MedicineRepository get _repository => ref.read(medicineRepositoryProvider);

  @override
  Future<List<PrescriptionModel>> build() async {
    return _repository.getPrescriptions();
  }

  Future<void> loadPrescriptions() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _repository.getPrescriptions());
  }
}

final prescriptionListProvider = AsyncNotifierProvider<PrescriptionListNotifier, List<PrescriptionModel>>(() {
  return PrescriptionListNotifier();
});
