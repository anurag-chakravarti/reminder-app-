import 'package:flutter/material.dart';

class ReminderTimePicker extends StatelessWidget {
  final TimeOfDay selectedTime;
  final ValueChanged<TimeOfDay> onTimePicked;

  const ReminderTimePicker({
    super.key,
    required this.selectedTime,
    required this.onTimePicked,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () async {
        final picked = await showTimePicker(
          context: context,
          initialTime: selectedTime,
        );
        if (picked != null) {
          onTimePicked(picked);
        }
      },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: "Choose Time",
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(selectedTime.format(context)),
            const Icon(Icons.access_time),
          ],
        ),
      ),
    );
  }
}
