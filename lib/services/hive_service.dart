import 'package:background_message/model/notification_data.dart';
import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';

class HiveService {
  static const String notificationBox = 'notifications_box';
  static Box? _notificationBox;

  static Future<void> init() async {
    try {
      final appDocumentDir = await getApplicationDocumentsDirectory();
      Hive.init(appDocumentDir.path);
      _notificationBox = await Hive.openBox(notificationBox);
    } catch (e) {
      print('Hive initialization error: $e');
    }
  }

  static Future<void> saveNotification(NotificationData notification) async {
    if (_notificationBox != null) {
      await _notificationBox!.put(notification.id, notification.toMap());
    }
  }

  static List<NotificationData> getAllNotifications() {
    if (_notificationBox == null) return [];

    final notifications = _notificationBox!.values
        .map(
          (data) =>
              NotificationData.fromMap(Map<String, dynamic>.from(data as Map)),
        )
        .toList();

    notifications.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return notifications;
  }

  static Future<void> clearAllNotifications() async {
    if (_notificationBox != null) {
      await _notificationBox!.clear();
    }
  }

  static int get notificationCount {
    return _notificationBox?.length ?? 0;
  }

  static Future<void> close() async {
    if (_notificationBox != null && _notificationBox!.isOpen) {
      await _notificationBox!.close();
    }
  }
}
