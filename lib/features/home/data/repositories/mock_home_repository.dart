import '../../domain/models/reminder_model.dart';
import '../../domain/repositories/home_repository.dart';

class MockHomeRepositoryImpl implements HomeRepository {
  // In-memory mock data
  final List<ReminderModel> _reminders = [
    ReminderModel(
      id: '1',
      medicineName: 'Panadol Extra',
      dosage: '1 viÃªn',
      time: DateTime.now().copyWith(hour: 8, minute: 0),
      isTaken: true,
    ),
    ReminderModel(
      id: '2',
      medicineName: 'Vitamin C',
      dosage: '1 viÃªn',
      time: DateTime.now().copyWith(hour: 12, minute: 0),
      isTaken: false,
    ),
    ReminderModel(
      id: '3',
      medicineName: 'Amoxicillin',
      dosage: '1 viÃªn',
      time: DateTime.now().copyWith(hour: 20, minute: 0),
      isTaken: false,
    ),
  ];

  @override
  Future<List<ReminderModel>> getTodayReminders() async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 800));
    return _reminders;
  }

  @override
  Future<void> markReminderAsTaken(String reminderId) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 300));
    final index = _reminders.indexWhere((r) => r.id == reminderId);
    if (index != -1) {
      _reminders[index] = _reminders[index].copyWith(isTaken: true);
    }
  }
}
