import 'dart:async';
import '../../data/repositories/local_medicine_repository.dart';
import '../../../../core/notifications/notification_service.dart';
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
    return ref.watch(medicineRepositoryProvider).getMedicines();
  }

  Future<void> loadMedicines() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _repository.getMedicines());
    ref.read(prescriptionListProvider.notifier).loadPrescriptions();
  }

  Future<void> _refresh() async {
    state = AsyncData(await _repository.getMedicines());
    ref.invalidate(prescriptionListProvider);
    final repository = _repository;
    if (repository is LocalMedicineRepository) {
      await NotificationService.instance.reconcile(repository);
    }
  }

  Future<void> updateQuantity(String id, int delta) async {
    await _repository.updateQuantity(id, delta);
    ref.invalidate(medicineTransactionsProvider(id));
    await _refresh();
  }

  Future<void> addMedicine(MedicineModel medicine) async {
    await _repository.addMedicine(medicine);
    ref.invalidate(medicineTransactionsProvider(medicine.id));
    await _refresh();
  }

  Future<void> updateMedicine(MedicineModel medicine) async {
    await _repository.updateMedicine(medicine);
    ref.invalidate(medicineTransactionsProvider(medicine.id));
    await _refresh();
  }

  Future<void> deleteMedicine(String id) async {
    await _repository.deleteMedicine(id);
    ref.invalidate(medicineTransactionsProvider(id));
    await _refresh();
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
    return ref.watch(medicineRepositoryProvider).getPrescriptions();
  }

  Future<void> loadPrescriptions() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _repository.getPrescriptions());
  }

  Future<void> _refresh() async {
    state = AsyncData(await _repository.getPrescriptions());
    ref.invalidate(medicineListProvider);
    final repository = _repository;
    if (repository is LocalMedicineRepository) {
      await NotificationService.instance.reconcile(repository);
    }
  }

  Future<void> addPrescription(PrescriptionModel prescription) async {
    await _repository.addPrescription(prescription);
    await _refresh();
  }

  Future<void> deletePrescription(String id) async {
    await _repository.deletePrescription(id);
    await _refresh();
  }

  Future<void> updatePrescriptionQuantity(String id, int delta) async {
    await _repository.updatePrescriptionQuantity(id, delta);
    await _refresh();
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
