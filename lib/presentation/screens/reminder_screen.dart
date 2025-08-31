import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../../domain/entities/reminder_entity.dart';
import '../bloc/reminder_bloc.dart';
import '../bloc/reminder_event.dart';
import '../bloc/reminder_state.dart';
import '../widgets/reminder_dropdown.dart';
import '../widgets/reminder_time_picker.dart';

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

class ReminderScreen extends StatefulWidget {
  const ReminderScreen({super.key});

  @override
  State<ReminderScreen> createState() => _ReminderScreenState();
}

class _ReminderScreenState extends State<ReminderScreen>
    with SingleTickerProviderStateMixin {
  String selectedDay = 'Monday';
  TimeOfDay selectedTime = TimeOfDay.now();
  String selectedActivity = 'Wake up';

  late AnimationController _animationController;
  late Animation<double> _fadeIn;

  final List<String> days = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
  final List<String> activities = [
    'Wake up',
    'Go to gym',
    'Breakfast',
    'Meetings',
    'Lunch',
    'Quick nap',
    'Go to library',
    'Dinner',
    'Go to sleep',
  ];

  final Map<String, IconData> activityIcons = {
    'Wake up': Icons.wb_sunny,
    'Go to gym': Icons.fitness_center,
    'Breakfast': Icons.free_breakfast,
    'Meetings': Icons.event_note,
    'Lunch': Icons.lunch_dining,
    'Quick nap': Icons.hotel,
    'Go to library': Icons.menu_book,
    'Dinner': Icons.dinner_dining,
    'Go to sleep': Icons.nightlight_round,
  };

  @override
  void initState() {
    super.initState();
    tz.initializeTimeZones();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fadeIn = Tween<double>(begin: 0.0, end: 1.0).animate(_animationController);
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  tz.TZDateTime _nextInstanceOfTime(TimeOfDay time) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    );
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    return scheduledDate;
  }

  void scheduleNotification(ReminderEntity reminder) async {
    const androidDetails = AndroidNotificationDetails(
      'daily_reminder_channel',
      'Daily Reminders',
      channelDescription: 'This channel triggers daily reminder notifications',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      sound: RawResourceAndroidNotificationSound('chime'),
    );

    const notificationDetails = NotificationDetails(android: androidDetails);

    final scheduledTime = _nextInstanceOfTime(reminder.time);

    await flutterLocalNotificationsPlugin.zonedSchedule(
      reminder.hashCode,
      reminder.activity,
      'Reminder for ${reminder.activity}',
      scheduledTime,
      notificationDetails,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  void _setReminder(
    BuildContext context,
    List<ReminderEntity> existingReminders,
  ) {
    final reminder = ReminderEntity(
      day: selectedDay,
      time: selectedTime,
      activity: selectedActivity,
    );

    final isDuplicate = existingReminders.any(
      (r) =>
          r.day == reminder.day &&
          r.time.hour == reminder.time.hour &&
          r.time.minute == reminder.time.minute &&
          r.activity == reminder.activity,
    );

    if (isDuplicate) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Reminder already exists!')));
      return;
    }

    context.read<ReminderBloc>().add(AddReminderEvent(reminder));
    scheduleNotification(reminder);

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Reminder set successfully!')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('🧘 Daily Reminder'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.deepPurple,
        elevation: 1,
      ),
      body: FadeTransition(
        opacity: _fadeIn,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: BlocBuilder<ReminderBloc, ReminderState>(
            builder: (context, state) {
              final reminders = state is ReminderLoaded ? state.reminders : [];

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ReminderDropdown(
                    label: 'Select Day',
                    value: selectedDay,
                    items: days,
                    onChanged: (val) =>
                        setState(() => selectedDay = val ?? selectedDay),
                  ),
                  const SizedBox(height: 12),
                  ReminderTimePicker(
                    selectedTime: selectedTime,
                    onTimePicked: (time) => setState(() => selectedTime = time),
                  ),
                  const SizedBox(height: 12),
                  ReminderDropdown(
                    label: 'Select Activity',
                    value: selectedActivity,
                    items: activities,
                    onChanged: (val) => setState(
                      () => selectedActivity = val ?? selectedActivity,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Center(
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE6E6FA),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: TextButton.icon(
                        onPressed: () => _setReminder(
                          context,
                          reminders.cast<ReminderEntity>(),
                        ),
                        icon: const Icon(
                          Icons.alarm_add,
                          color: Colors.deepPurple,
                        ),
                        label: const Text(
                          "Set Reminder",
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.deepPurple,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          foregroundColor: Colors.deepPurple,
                          backgroundColor: Colors.transparent,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
                  const Text(
                    "Scheduled Reminders",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: reminders.isEmpty
                        ? const Center(
                            child: Text(
                              'No reminders yet.',
                              style: TextStyle(color: Colors.grey),
                            ),
                          )
                        : ListView.builder(
                            itemCount: reminders.length,
                            itemBuilder: (context, index) {
                              final icon =
                                  activityIcons[reminders[index].activity];

                              return Dismissible(
                                key: Key(reminders[index].hashCode.toString()),
                                background: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.red,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  alignment: Alignment.centerRight,
                                  padding: const EdgeInsets.only(right: 20),
                                  child: const Icon(
                                    Icons.delete,
                                    color: Colors.white,
                                  ),
                                ),
                                direction: DismissDirection.endToStart,
                                onDismissed: (_) {
                                  context.read<ReminderBloc>().add(
                                    RemoveReminderEvent(reminders[index]),
                                  );
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Reminder deleted'),
                                    ),
                                  );
                                },
                                child: Card(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  elevation: 3,
                                  child: ListTile(
                                    leading: Icon(
                                      icon ?? Icons.alarm,
                                      size: 28,
                                      color: Colors.deepPurple,
                                    ),
                                    title: Text(reminders[index].activity),
                                    subtitle: Text(
                                      '${reminders[index].day} - ${reminders[index].time.format(context)}',
                                    ),
                                    trailing: IconButton(
                                      icon: const Icon(
                                        Icons.close,
                                        color: Colors.red,
                                      ),
                                      onPressed: () {
                                        context.read<ReminderBloc>().add(
                                          RemoveReminderEvent(reminders[index]),
                                        );
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          const SnackBar(
                                            content: Text('Reminder deleted'),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
