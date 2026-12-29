import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Local (on-device) notifications, e.g. event reminders.
///
/// Work in progress: permission is requested at start-up (see main.dart) but
/// nothing calls [scheduleNotification] yet. The idea is to schedule one for
/// each event at `startTime - reminderMinutes`.
class NotificationService {
  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();

  /// Call once before scheduling anything.
  Future<void> init() async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    await _plugin.initialize(const InitializationSettings(android: android));
    await requestNotificationPermission();
    tz_data.initializeTimeZones();
  }

  Future<void> requestNotificationPermission() async {
    if (await Permission.notification.isGranted) return;
    final status = await Permission.notification.request();
    if (status.isDenied) debugPrint('Notification permission denied.');
  }

  Future<void> scheduleNotification(
    int id,
    String title,
    String body,
    DateTime scheduledDate,
  ) {
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'event_reminders',
        'Event reminders',
        channelDescription: 'Reminders for calendar events',
        importance: Importance.max,
        priority: Priority.high,
        showWhen: false,
      ),
    );
    return _plugin.zonedSchedule(
      id,
      title,
      body,
      tz.TZDateTime.from(scheduledDate, tz.local),
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  Future<void> cancelNotification(int id) => _plugin.cancel(id);
}
