import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/vaccine_model.dart';
import '../../domain/models/lab_result_model.dart';
import '../../domain/repositories/health_records_repository.dart';
import '../../data/repositories/mock_health_records_repository.dart';

final healthRecordsRepositoryProvider = Provider<HealthRecordsRepository>((
  ref,
) {
  return MockHealthRecordsRepositoryImpl();
});

class VaccinesNotifier extends AsyncNotifier<List<VaccineModel>> {
  HealthRecordsRepository get _repository =>
      ref.read(healthRecordsRepositoryProvider);

  @override
  FutureOr<List<VaccineModel>> build() async {
    return _repository.getVaccines();
  }

  Future<void> loadVaccines() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _repository.getVaccines());
  }

  Future<void> addVaccine(VaccineModel vaccine) async {
    try {
      await _repository.addVaccine(vaccine);
      if (state.hasValue) {
        state = AsyncData([...state.value!, vaccine]);
      }
    } catch (e) {
      loadVaccines();
    }
  }

  Future<void> deleteVaccine(String id) async {
    try {
      await _repository.deleteVaccine(id);
      if (state.hasValue) {
        final current = List<VaccineModel>.from(state.value!);
        current.removeWhere((v) => v.id == id);
        state = AsyncData(current);
      }
    } catch (e) {
      loadVaccines();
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
    return _repository.getLabResults();
  }

  Future<void> loadLabResults() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _repository.getLabResults());
  }

  Future<void> addLabResult(LabResultModel result) async {
    try {
      await _repository.addLabResult(result);
      if (state.hasValue) {
        state = AsyncData([result, ...state.value!]);
      }
    } catch (e) {
      loadLabResults();
    }
  }

  Future<void> deleteLabResult(String id) async {
    try {
      await _repository.deleteLabResult(id);
      if (state.hasValue) {
        final current = List<LabResultModel>.from(state.value!);
        current.removeWhere((lr) => lr.id == id);
        state = AsyncData(current);
      }
    } catch (e) {
      loadLabResults();
    }
  }
}

final labResultsProvider =
    AsyncNotifierProvider<LabResultsNotifier, List<LabResultModel>>(() {
      return LabResultsNotifier();
    });
