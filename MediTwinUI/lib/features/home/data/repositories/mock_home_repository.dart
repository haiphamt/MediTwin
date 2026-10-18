import '../../domain/models/reminder_model.dart';
import '../../domain/repositories/home_repository.dart';

class MockHomeRepositoryImpl implements HomeRepository {
  // In-memory mock data
  final List<ReminderModel> _reminders = [
    ReminderModel(
      id: '1',
      medicineName: 'Panadol Extra',
      dosage: '1 viên',
      time: DateTime.now().copyWith(hour: 8, minute: 0),
      isTaken: true,
      medicineId: '1',
    ),
    ReminderModel(
      id: '2',
      medicineName: 'Điều trị viêm họng',

      dosage: '3 loại thuốc',
      time: DateTime.now().copyWith(hour: 12, minute: 0),
      isTaken: false,
      isPrescription: true,
      subMedicines: [
        {'name': 'Amoxicillin 500mg', 'dosage': '1 viên'},
        {'name': 'Alpha Choay', 'dosage': '2 viên'},
        {'name': 'Siro ho Prospan', 'dosage': '10ml'},
      ],
    ),
    ReminderModel(
      id: '3',
      medicineName: 'Vitamin C',
      dosage: '1 viên',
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

  @override
  Future<void> addReminder(ReminderModel reminder) async {
    await Future.delayed(const Duration(milliseconds: 200));
    _reminders.add(reminder);
  }
}
