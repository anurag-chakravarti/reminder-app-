import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/entities/reminder_entity.dart';
import '../../../domain/repositories/reminder_repository.dart';
import '../../domain/ usecases/add_reminder_usecase.dart';
import 'reminder_event.dart';
import 'reminder_state.dart';

class ReminderBloc extends Bloc<ReminderEvent, ReminderState> {
  final AddReminderUseCase addUseCase;
  final ReminderRepository repository;

  ReminderBloc(this.addUseCase, this.repository) : super(ReminderInitial()) {
    on<AddReminderEvent>((event, emit) async {
      await addUseCase(event.reminder);
      final updated = await repository.getRemindersForDay(event.reminder.day);
      emit(ReminderLoaded(updated));
    });

    on<LoadRemindersEvent>((event, emit) async {
      final reminders = await repository.getRemindersForDay(event.day);
      emit(ReminderLoaded(reminders));
    });

    on<RemoveReminderEvent>((event, emit) async {
      if (state is ReminderLoaded) {
        final currentReminders = (state as ReminderLoaded).reminders;

        final updatedReminders = List<ReminderEntity>.from(currentReminders)
          ..remove(event.reminder);

        await repository.deleteReminder(event.reminder);

        emit(ReminderLoaded(updatedReminders));
      }
    });
  }
}
