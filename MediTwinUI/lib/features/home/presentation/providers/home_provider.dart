import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/reminder_model.dart';
import '../../domain/repositories/home_repository.dart';
import '../../data/repositories/mock_home_repository.dart';
import '../../../medicine/presentation/providers/medicine_list_provider.dart';
import '../../../medicine/domain/models/medicine_model.dart';

final homeRepositoryProvider = Provider<HomeRepository>((ref) {
  return MockHomeRepositoryImpl();
});

class HomeReminders extends AsyncNotifier<List<ReminderModel>> {
  @override
  Future<List<ReminderModel>> build() async {
    return ref.watch(homeRepositoryProvider).getTodayReminders();
  }

  Future<void> markAsTaken(String id) async {
    final previousState = state;
    state = const AsyncLoading();

    try {
      await ref.read(homeRepositoryProvider).markReminderAsTaken(id);
      final list = await ref.read(homeRepositoryProvider).getTodayReminders();
      final reminder = list.firstWhere((r) => r.id == id);

      if (reminder.medicineId != null) {
        await ref
            .read(medicineListProvider.notifier)
            .updateQuantity(reminder.medicineId!, -1);
      } else if (reminder.isPrescription && reminder.subMedicines != null) {
        final medicines = await ref.read(medicineListProvider.future);
        for (final sub in reminder.subMedicines!) {
          final name = sub['name'] ?? '';
          final matched = medicines.firstWhere(
            (m) =>
                name.toLowerCase().contains(m.name.toLowerCase()) ||
                m.name.toLowerCase().contains(name.toLowerCase()),
            orElse: () =>
                const MedicineModel(id: '', name: '', type: MedicineType.otc),
          );
          if (matched.id.isNotEmpty) {
            final dosageStr = sub['dosage'] ?? '1';
            final count =
                int.tryParse(
                  RegExp(r'\d+').firstMatch(dosageStr)?.group(0) ?? '1',
                ) ??
                1;
            await ref
                .read(medicineListProvider.notifier)
                .updateQuantity(matched.id, -count);
          }
        }
      }

      state = AsyncData(list);
    } catch (e, st) {
      state = AsyncError(e, st);
      if (previousState.hasValue) {
        state = AsyncData(previousState.value!);
      }
    }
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
