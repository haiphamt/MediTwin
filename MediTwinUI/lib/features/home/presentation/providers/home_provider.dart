import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/reminder_model.dart';
import '../../domain/repositories/home_repository.dart';
import '../../data/repositories/mock_home_repository.dart';
import '../../../medicine/presentation/providers/medicine_list_provider.dart';
import '../../../medicine/data/repositories/mock_medicine_repository.dart';
import '../../../medicine/data/repositories/local_medicine_repository.dart';
import '../../../medicine/data/repositories/remote_medicine_repository.dart';
import '../../../../core/notifications/notification_service.dart';
import '../../../../core/notifications/mobile_sync_service.dart';
import 'dart:async';
import 'adherence_provider.dart';

final homeRepositoryProvider = Provider<HomeRepository>((ref) {
  return MockHomeRepositoryImpl();
});

class HomeReminders extends AsyncNotifier<List<ReminderModel>> {
  @override
  Future<List<ReminderModel>> build() async {
    ref.watch(medicineListProvider);
    final repository = ref.watch(medicineRepositoryProvider);
    if (repository is LocalMedicineRepository) {
      return repository.todayReminders();
    }
    if (repository is RemoteMedicineRepository) {
      return repository.todayReminders();
    }
    return ref.watch(homeRepositoryProvider).getTodayReminders();
  }

  Future<void> markAsTaken(String id) async {
    final repository = ref.read(medicineRepositoryProvider);
    if (repository is LocalMedicineRepository) {
      await repository.takeOccurrence(id);
      ref.invalidate(adherenceProvider);
      await NotificationService.instance.cancelOccurrence(id);
      unawaited(MobileSyncService.flush());
      ref.invalidate(medicineListProvider);
      state = AsyncData(await repository.todayReminders());
      return;
    }
    if (repository is RemoteMedicineRepository) {
      await repository.takeOccurrence(id);
      ref.invalidate(adherenceProvider);
      ref.invalidate(medicineListProvider);
      state = AsyncData(await repository.todayReminders());
      return;
    }
    await ref.read(homeRepositoryProvider).markReminderAsTaken(id);
    state = AsyncData(
      await ref.read(homeRepositoryProvider).getTodayReminders(),
    );
  }

  Future<void> addReminder(ReminderModel reminder) async {
    try {
      await ref.read(homeRepositoryProvider).addReminder(reminder);
      if (state.hasValue) {
        state = AsyncData([...state.value!, reminder]);
      } else {
        final list = await ref.read(homeRepositoryProvider).getTodayReminders();
        state = AsyncData(list);
      }
    } catch (e) {
      final list = await ref.read(homeRepositoryProvider).getTodayReminders();
      state = AsyncData(list);
    }
  }
}

final homeRemindersProvider =
    AsyncNotifierProvider<HomeReminders, List<ReminderModel>>(() {
      return HomeReminders();
    });
