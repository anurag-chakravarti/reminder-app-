import '../entities/reminder_entity.dart';

abstract class ReminderRepository {
  Future<void> addReminder(ReminderEntity reminder);
  Future<List<ReminderEntity>> getRemindersForDay(String day);
  Future<void> deleteReminder(ReminderEntity reminder);
}
