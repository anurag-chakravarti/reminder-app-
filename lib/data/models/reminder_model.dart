import '../../domain/entities/reminder_entity.dart';

class ReminderModel extends ReminderEntity {
  ReminderModel({
    required super.day,
    required super.time,
    required super.activity,
  });
}
