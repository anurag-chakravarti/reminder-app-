import '../../domain/entities/reminder_entity.dart';

final List<ReminderEntity> _reminders = [];

class LocalReminderDatasource {
  Future<void> addReminder(ReminderEntity reminder) async {
    _reminders.add(reminder);
  }

  Future<List<ReminderEntity>> getRemindersForDay(String day) async {
    return _reminders.where((r) => r.day == day).toList();
  }

  Future<void> deleteReminder(ReminderEntity reminder) async {
    _reminders.removeWhere(
      (r) =>
          r.day == reminder.day &&
          r.time.hour == reminder.time.hour &&
          r.time.minute == reminder.time.minute &&
          r.activity == reminder.activity,
    );
  }
}
