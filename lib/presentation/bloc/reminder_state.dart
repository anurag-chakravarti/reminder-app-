import 'package:equatable/equatable.dart';
import '../../../domain/entities/reminder_entity.dart';

abstract class ReminderState extends Equatable {
  @override
  List<Object?> get props => [];
}

class ReminderInitial extends ReminderState {}

class ReminderLoaded extends ReminderState {
  final List<ReminderEntity> reminders;

  ReminderLoaded(this.reminders);

  @override
  List<Object?> get props => [reminders];
}
