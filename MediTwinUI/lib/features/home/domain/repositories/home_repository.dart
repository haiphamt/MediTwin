import '../models/reminder_model.dart';

abstract class HomeRepository {
  /// Fetches the reminders for today.
  Future<List<ReminderModel>> getTodayReminders();

  /// Marks a specific reminder as taken.
  Future<void> markReminderAsTaken(String reminderId);

  /// Adds a new schedule reminder.
  Future<void> addReminder(ReminderModel reminder);
}
