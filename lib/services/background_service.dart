import 'package:background_message/model/notification_data.dart';
import 'package:workmanager/workmanager.dart';
import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';
import 'hive_service.dart';
import 'awesome_notification_service.dart';

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    try {
      // Initialize Hive in background
      if (!Hive.isBoxOpen(HiveService.notificationBox)) {
        final appDocumentDir = await getApplicationDocumentsDirectory();
        Hive.init(appDocumentDir.path);
        await Hive.openBox(HiveService.notificationBox);
      }

      // Create notification data
      final now = DateTime.now();
      final notificationId = now.millisecondsSinceEpoch ~/ 1000;
      final notification = NotificationData(
        title: 'Background Service',
        body:
            'App is running in background! ${now.hour}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}',
      );

      // Save to Hive
      await HiveService.saveNotification(notification);

      // Show awesome notification
      await AwesomeNotificationService.showBackgroundNotification(
        title: notification.title,
        body: notification.body,
        id: notificationId,
      );

      print('Background task executed at ${now.toString()}');

      return Future.value(true);
    } catch (e) {
      print('Background task error: $e');
      return Future.value(false);
    }
  });
}

class BackgroundService {
  static Future<void> initialize() async {
    await Workmanager().initialize(callbackDispatcher, isInDebugMode: false);
  }

  static Future<void> startBackgroundService() async {
    await Workmanager().registerPeriodicTask(
      'backgroundNotificationTask',
      'backgroundNotification',
      frequency: const Duration(minutes: 3),
      initialDelay: const Duration(seconds: 10),
      constraints: Constraints(
        networkType: NetworkType.connected,
        //batteryNotLow: true,
      ),
    );
  }

  static Future<void> stopBackgroundService() async {
    await Workmanager().cancelByUniqueName('backgroundNotificationTask');
  }

  static Future<void> testImmediateTask() async {
    await Workmanager().registerOneOffTask(
      'testTask',
      'backgroundNotification',
      initialDelay: const Duration(seconds: 2),
    );
  }
}
