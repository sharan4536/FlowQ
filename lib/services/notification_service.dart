import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter/foundation.dart';
import '../models/reminder_settings.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  
  static Future<void> init() async {
    if (kIsWeb) return;
    tz.initializeTimeZones();
    const AndroidInitializationSettings androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const DarwinInitializationSettings iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true, 
      requestBadgePermission: true, 
      requestSoundPermission: true
    );
    const InitializationSettings initSettings = InitializationSettings(android: androidSettings, iOS: iosSettings);
    await _plugin.initialize(settings: initSettings);
  }

  static Future<void> scheduleReminders(ReminderSettings settings) async {
    if (kIsWeb) return;
    await _plugin.cancelAll();
    
    if (!settings.isEnabled || settings.intervalMinutes <= 0) return;

    final now = DateTime.now();
    int notificationId = 0;
    
    for (int day = 0; day < 7; day++) {
      DateTime currentDate = now.add(Duration(days: day));
      
      DateTime wake = DateTime(currentDate.year, currentDate.month, currentDate.day, settings.startTime.hour, settings.startTime.minute);
      DateTime sleep = DateTime(currentDate.year, currentDate.month, currentDate.day, settings.endTime.hour, settings.endTime.minute);
      
      if (sleep.isBefore(wake)) {
        sleep = sleep.add(const Duration(days: 1));
      }

      DateTime reminderTime = wake.add(Duration(minutes: settings.intervalMinutes));

      while (reminderTime.isBefore(sleep)) {
        if (reminderTime.isAfter(now)) {
           if (notificationId >= 64) return;
           await _plugin.zonedSchedule(
             id: notificationId,
             title: 'Time to hydrate! 💧',
             body: 'Stay on track with your water goal.',
             scheduledDate: tz.TZDateTime.from(reminderTime, tz.local),
             notificationDetails: const NotificationDetails(
               android: AndroidNotificationDetails('hydration_channel', 'Hydration Reminders', channelDescription: 'Reminders to drink water', importance: Importance.high),
               iOS: DarwinNotificationDetails()
             ),
             androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
           );
           notificationId++;
        }
        reminderTime = reminderTime.add(Duration(minutes: settings.intervalMinutes));
      }
    }
  }
}
