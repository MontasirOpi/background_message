import 'package:background_message/home_screen.dart';
import 'package:flutter/material.dart';
import 'services/hive_service.dart';
import 'services/background_service.dart';
import 'services/awesome_notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize services
  await HiveService.init();
  await AwesomeNotificationService.initialize();
  AwesomeNotificationService.setNotificationActionListeners();
  await BackgroundService.initialize();

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Background Message',
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      home: HomeScreen(),
    );
  }
}
