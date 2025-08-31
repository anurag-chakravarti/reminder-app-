import 'package:flutter/material.dart';

class ReminderEntity {
  final String day;
  final TimeOfDay time;
  final String activity;

  ReminderEntity({
    required this.day,
    required this.time,
    required this.activity,
  });
}
