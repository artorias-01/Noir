import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter_timezone/flutter_timezone.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

static Future<void> initialize() async {
    // 1. Initialize Timezones
    tz.initializeTimeZones();
    final tzInfo = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(tzInfo.identifier));

    // 2. Setup Notifications
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notificationsPlugin.initialize(initSettings);

    // --- NEW: Request Android Permissions ---
    final androidPlugin = _notificationsPlugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    
    if (androidPlugin != null) {
      // Triggers the "Allow notifications?" popup
      await androidPlugin.requestNotificationsPermission(); 
      // Asks system for permission to fire alarms at exact times
      await androidPlugin.requestExactAlarmsPermission();
    }
    // ----------------------------------------
  }

  // Your existing test notification
  static Future<void> showTestNotification() async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails('test_channel', 'Test Notifications',
            importance: Importance.max, priority: Priority.high);
    const NotificationDetails details = NotificationDetails(
        android: androidDetails, iOS: DarwinNotificationDetails());

    await _notificationsPlugin.show(
      0,
      '🌱 Habit Tracker',
      'This is a test reminder!',
      details,
    );
  }

  // NEW: Schedule a daily habit reminder
  static Future<void> scheduleDailyReminder({
    required int id, // A unique number for each habit
    required String title,
    required String body,
    required int hour,
    required int minute,
  }) async {
    // Figure out the next time this specific hour/minute occurs
    tz.TZDateTime scheduledDate = _nextInstanceOfTime(hour, minute);

    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'daily_habit_channel',
      'Daily Habit Reminders',
      channelDescription: 'Reminders to complete your daily habits',
      importance: Importance.max,
      priority: Priority.high,
    );

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: DarwinNotificationDetails(),
    );

    await _notificationsPlugin.zonedSchedule(
      id,
      title,
      body,
      scheduledDate,
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time, // This makes it repeat daily!
    );
  }

  // Helper method to calculate the exact next time the reminder should fire
  static tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduledDate =
        tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    return scheduledDate;
  }
  // --- NEW: Cancel an alarm when a habit is deleted ---
  static Future<void> cancelReminder(int id) async {
    await _notificationsPlugin.cancel(id);
  }
}