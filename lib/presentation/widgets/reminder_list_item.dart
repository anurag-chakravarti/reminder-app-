import 'package:flutter/material.dart';
import '../../domain/entities/reminder_entity.dart';

class ReminderListItem extends StatelessWidget {
  final ReminderEntity reminder;
  final VoidCallback onDelete;

  const ReminderListItem({
    super.key,
    required this.reminder,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      color: Colors.white,
      child: ListTile(
        leading: const Icon(Icons.alarm, color: Colors.deepPurple),
        title: Text(reminder.activity),
        subtitle: Text('${reminder.day} - ${reminder.time.format(context)}'),
        trailing: IconButton(
          icon: const Icon(Icons.delete, color: Colors.red),
          onPressed: onDelete,
        ),
      ),
    );
  }
}
