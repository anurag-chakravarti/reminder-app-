import 'package:equatable/equatable.dart';
import '../../../domain/entities/reminder_entity.dart';

abstract class ReminderEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class AddReminderEvent extends ReminderEvent {
  final ReminderEntity reminder;

  AddReminderEvent(this.reminder);
}

class LoadRemindersEvent extends ReminderEvent {
  final String day;

  LoadRemindersEvent(this.day);
}

class RemoveReminderEvent extends ReminderEvent {
  final ReminderEntity reminder;

  RemoveReminderEvent(this.reminder);
}
