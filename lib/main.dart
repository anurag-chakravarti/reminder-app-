import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart'; // ✅ ADD THIS
import 'package:permission_handler/permission_handler.dart';
import 'data/datasources/local_reminder_datasource.dart';
import 'data/repositories/reminder_repository_impl.dart';
import 'domain/ usecases/add_reminder_usecase.dart';
import 'presentation/bloc/reminder_bloc.dart';
import 'presentation/bloc/reminder_event.dart';
import 'presentation/screens/reminder_screen.dart';

// Global instance of local notification plugin
final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Android notification settings
  const AndroidInitializationSettings androidInitSettings =
      AndroidInitializationSettings('@mipmap/ic_launcher');

  const InitializationSettings initSettings = InitializationSettings(
    android: androidInitSettings,
  );

  // Initialize the plugin
  await flutterLocalNotificationsPlugin.initialize(initSettings);

  // Request POST_NOTIFICATIONS permission (Android 13+)
  if (Platform.isAndroid && Platform.version.contains('13')) {
    final status = await Permission.notification.request();
    if (status != PermissionStatus.granted) {}
  }

  // Setup repository and BLoC
  final datasource = LocalReminderDatasource();
  final repository = ReminderRepositoryImpl(datasource);

  runApp(MyApp(repository));
}

class MyApp extends StatelessWidget {
  final ReminderRepositoryImpl repository;

  const MyApp(this.repository, {super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BellBuddy',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.light(useMaterial3: true).copyWith(
        primaryColor: Colors.deepPurple,
        scaffoldBackgroundColor: Colors.grey[100],
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0,
        ),
      ),
      home: BlocProvider(
        create: (_) =>
            ReminderBloc(AddReminderUseCase(repository), repository)
              ..add(LoadRemindersEvent('Monday')),
        child: const ReminderScreen(),
      ),
    );
  }
}
