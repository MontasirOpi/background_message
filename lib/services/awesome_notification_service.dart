import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:flutter/material.dart';

class AwesomeNotificationService {
  static final AwesomeNotifications _notifications = AwesomeNotifications();

  static Future<void> initialize() async {
    await _notifications.initialize(
      null, // Use default app icon
      [
        NotificationChannel(
          channelKey: 'background_channel',
          channelName: 'Background Notifications',
          channelDescription: 'Notifications from background service',
          defaultColor: Colors.blue,
          ledColor: Colors.blue,
          importance: NotificationImportance.High,
          channelShowBadge: true,
          playSound: true,
          enableVibration: true,
        ),
      ],
    );

    // Request notification permissions
    await _notifications.isNotificationAllowed().then((isAllowed) {
      if (!isAllowed) {
        _notifications.requestPermissionToSendNotifications();
      }
    });
  }

  static Future<void> showNotification({
    required String title,
    required String body,
    int id = 0,
  }) async {
    await _notifications.createNotification(
      content: NotificationContent(
        id: id,
        channelKey: 'background_channel',
        title: title,
        body: body,
        notificationLayout: NotificationLayout.Default,
        autoDismissible: true,
        category: NotificationCategory.Message,
        payload: {'notificationId': id.toString()},
      ),
    );
  }

  static Future<void> showBackgroundNotification({
    required String title,
    required String body,
    int id = 0,
  }) async {
    // This method is specifically for background tasks
    await _notifications.createNotification(
      content: NotificationContent(
        id: id,
        channelKey: 'background_channel',
        title: title,
        body: body,
        notificationLayout: NotificationLayout.Default,
        autoDismissible: true,
        category: NotificationCategory.Service,
        payload: {
          'source': 'background',
          'timestamp': DateTime.now().toIso8601String(),
        },
      ),
      actionButtons: [
        NotificationActionButton(
          key: 'VIEW',
          label: 'View',
          actionType: ActionType.SilentAction,
        ),
        NotificationActionButton(
          key: 'DISMISS',
          label: 'Dismiss',
          actionType: ActionType.DismissAction,
        ),
      ],
    );
  }

  static Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }

  static Future<void> cancelNotification(int id) async {
    await _notifications.cancel(id);
  }

  // Method to set up action listeners (call this in main.dart)
  static void setNotificationActionListeners() {
    // Listen for notification actions
    _notifications.setListeners(
      onActionReceivedMethod: onActionReceivedMethod,
      onNotificationCreatedMethod: onNotificationCreatedMethod,
      onNotificationDisplayedMethod: onNotificationDisplayedMethod,
      onDismissActionReceivedMethod: onDismissActionReceivedMethod,
    );
  }

  // Handle notification actions
  @pragma('vm:entry-point')
  static Future<void> onActionReceivedMethod(
    ReceivedAction receivedAction,
  ) async {
    print('Action received: ${receivedAction.buttonKeyPressed}');
    // You can handle actions here or forward them to your app logic
  }

  // Handle notification creation
  @pragma('vm:entry-point')
  static Future<void> onNotificationCreatedMethod(
    ReceivedNotification receivedNotification,
  ) async {
    print('Notification created: ${receivedNotification.title}');
  }

  // Handle notification display
  @pragma('vm:entry-point')
  static Future<void> onNotificationDisplayedMethod(
    ReceivedNotification receivedNotification,
  ) async {
    print('Notification displayed: ${receivedNotification.title}');
  }

  // Handle notification dismissal
  @pragma('vm:entry-point')
  static Future<void> onDismissActionReceivedMethod(
    ReceivedAction receivedAction,
  ) async {
    print('Notification dismissed: ${receivedAction.id}');
  }

  // Get the current notification instance
  static AwesomeNotifications get instance => _notifications;
}
