import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/models/reminder_model.dart';
import '../../domain/repositories/home_repository.dart';
import '../../data/repositories/mock_home_repository.dart';

part 'home_provider.g.dart';

@riverpod
HomeRepository homeRepository(Ref ref) {
  // Return the mock implementation for now
  return MockHomeRepositoryImpl();
}

@riverpod
class HomeReminders extends _$HomeReminders {
  @override
  FutureOr<List<ReminderModel>> build() async {
    return ref.watch(homeRepositoryProvider).getTodayReminders();
  }

  Future<void> markAsTaken(String id) async {
    final previousState = state;
    state = const AsyncLoading();
    
    try {
      await ref.read(homeRepositoryProvider).markReminderAsTaken(id);
      // Re-fetch to get the updated state
      state = AsyncData(await ref.read(homeRepositoryProvider).getTodayReminders());
    } catch (e, st) {
      state = AsyncError(e, st);
      // Fallback
      if (previousState.hasValue) {
        state = AsyncData(previousState.value!);
      }
    }
  }
}
