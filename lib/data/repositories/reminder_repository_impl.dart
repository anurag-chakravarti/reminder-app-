import '../../domain/entities/reminder_entity.dart';
import '../../domain/repositories/reminder_repository.dart';
import '../datasources/local_reminder_datasource.dart';

class ReminderRepositoryImpl implements ReminderRepository {
  final LocalReminderDatasource datasource;

  ReminderRepositoryImpl(this.datasource);

  @override
  Future<void> addReminder(ReminderEntity reminder) =>
      datasource.addReminder(reminder);

  @override
  Future<List<ReminderEntity>> getRemindersForDay(String day) =>
      datasource.getRemindersForDay(day);

  @override
  Future<void> deleteReminder(ReminderEntity reminder) =>
      datasource.deleteReminder(reminder);
}
