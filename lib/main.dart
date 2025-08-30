import 'package:background_message/model/notification_data.dart';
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
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Background Message',
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      home: HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<NotificationData> _notifications = [];
  bool _serviceRunning = false;

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  void _loadNotifications() {
    setState(() {
      _notifications = HiveService.getAllNotifications();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Background Message'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: _loadNotifications,
            tooltip: 'Refresh notifications',
          ),
          IconButton(
            icon: Icon(Icons.delete),
            onPressed: () async {
              await HiveService.clearAllNotifications();
              await AwesomeNotificationService.cancelAllNotifications();
              _loadNotifications();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('All notifications cleared')),
              );
            },
            tooltip: 'Clear all notifications',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Service Control Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                ElevatedButton(
                  onPressed: () async {
                    await BackgroundService.startBackgroundService();
                    setState(() {
                      _serviceRunning = true;
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Background service started! Will run every 1 minutes',
                        ),
                        duration: Duration(seconds: 3),
                      ),
                    );
                  },
                  child: Text('Start Service'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                ),
                ElevatedButton(
                  onPressed: () async {
                    await BackgroundService.stopBackgroundService();
                    setState(() {
                      _serviceRunning = false;
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Background service stopped'),
                        duration: Duration(seconds: 2),
                      ),
                    );
                  },
                  child: Text('Stop Service'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),

            SizedBox(height: 20),

            // Service Status
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _serviceRunning
                    ? Colors.green.shade100
                    : Colors.red.shade100,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: _serviceRunning ? Colors.green : Colors.red,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    _serviceRunning ? Icons.check_circle : Icons.error,
                    color: _serviceRunning ? Colors.green : Colors.red,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Service Status: ${_serviceRunning ? 'RUNNING' : 'STOPPED'}',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: _serviceRunning ? Colors.green : Colors.red,
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 20),

            // Notification Count
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Column(
                    children: [
                      Text(
                        'Total',
                        style: TextStyle(fontSize: 14, color: Colors.grey),
                      ),
                      Text(
                        '${_notifications.length}',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    children: [
                      Text(
                        'Last Update',
                        style: TextStyle(fontSize: 14, color: Colors.grey),
                      ),
                      Text(
                        _notifications.isNotEmpty
                            ? _notifications.first.timestamp
                                  .toString()
                                  .substring(11, 19)
                            : 'Never',
                        style: TextStyle(fontSize: 20),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            SizedBox(height: 20),

            // Notifications List
            Expanded(
              child: _notifications.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.notifications_none,
                            size: 64,
                            color: Colors.grey,
                          ),
                          SizedBox(height: 16),
                          Text(
                            'No notifications yet',
                            style: TextStyle(fontSize: 18, color: Colors.grey),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Start the service to receive background notifications',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: _notifications.length,
                      itemBuilder: (context, index) {
                        final notification = _notifications[index];
                        return Card(
                          margin: EdgeInsets.symmetric(vertical: 4),
                          child: ListTile(
                            leading: Icon(
                              Icons.notifications,
                              color: Colors.blue,
                            ),
                            title: Text(
                              notification.title,
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(notification.body),
                                SizedBox(height: 4),
                                Text(
                                  notification.timestamp.toString().substring(
                                    0,
                                    16,
                                  ),
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),

      // Test Button
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(
            onPressed: () async {
              final testNotification = NotificationData(
                title: 'Test Notification',
                body:
                    'Manual test at ${DateTime.now().toString().substring(11, 19)}',
              );
              await HiveService.saveNotification(testNotification);
              await AwesomeNotificationService.showNotification(
                title: testNotification.title,
                body: testNotification.body,
              );
              _loadNotifications();
            },
            child: Icon(Icons.add_alert),
            tooltip: 'Test Notification',
          ),
          SizedBox(height: 10),
          FloatingActionButton(
            onPressed: () async {
              await BackgroundService.testImmediateTask();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Test background task scheduled')),
              );
            },
            child: Icon(Icons.play_arrow),
            tooltip: 'Test Background Task',
            backgroundColor: Colors.orange,
          ),
        ],
      ),
    );
  }
}
