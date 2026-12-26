import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/vaccine_model.dart';
import '../../domain/models/lab_result_model.dart';
import '../../domain/repositories/health_records_repository.dart';
import '../../data/repositories/remote_health_repository.dart';
import '../../../../core/providers/user_provider.dart';

final healthRecordsRepositoryProvider = Provider<HealthRecordsRepository>((
  ref,
) {
  ref.watch(userProvider.select((user) => user?.id));
  return RemoteHealthRepository();
});

class VaccinesNotifier extends AsyncNotifier<List<VaccineModel>> {
  HealthRecordsRepository get _repository =>
      ref.read(healthRecordsRepositoryProvider);

  @override
  FutureOr<List<VaccineModel>> build() async {
    return ref.watch(healthRecordsRepositoryProvider).getVaccines();
  }

  Future<void> loadVaccines() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _repository.getVaccines());
  }

  Future<void> addVaccine(VaccineModel vaccine) async {
    final repository = _repository;
    await repository.addVaccine(vaccine);
    if (ref.mounted && identical(repository, _repository)) {
      ref.invalidateSelf();
    }
  }

  Future<void> deleteVaccine(String id) async {
    final repository = _repository;
    await repository.deleteVaccine(id);
    if (ref.mounted && identical(repository, _repository)) {
      ref.invalidateSelf();
    }
  }
}

final vaccinesProvider =
    AsyncNotifierProvider<VaccinesNotifier, List<VaccineModel>>(() {
      return VaccinesNotifier();
    });

class LabResultsNotifier extends AsyncNotifier<List<LabResultModel>> {
  HealthRecordsRepository get _repository =>
      ref.read(healthRecordsRepositoryProvider);

  @override
  FutureOr<List<LabResultModel>> build() async {
    return ref.watch(healthRecordsRepositoryProvider).getLabResults();
  }

  Future<void> loadLabResults() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _repository.getLabResults());
  }

  Future<void> addLabResult(LabResultModel result) async {
    final repository = _repository;
    await repository.addLabResult(result);
    if (ref.mounted && identical(repository, _repository)) {
      ref.invalidateSelf();
    }
  }

  Future<void> deleteLabResult(String id) async {
    final repository = _repository;
    await repository.deleteLabResult(id);
    if (ref.mounted && identical(repository, _repository)) {
      ref.invalidateSelf();
    }
  }
}

final labResultsProvider =
    AsyncNotifierProvider<LabResultsNotifier, List<LabResultModel>>(() {
      return LabResultsNotifier();
    });
