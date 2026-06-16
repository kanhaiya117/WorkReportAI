import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  NotificationService() : _plugin = FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;

  Future<void> initialize() async {
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const initSettings = InitializationSettings(android: androidSettings);
    await _plugin.initialize(initSettings);
  }

  Future<void> scheduleReportReminder() async {
    const androidDetails = AndroidNotificationDetails(
      'report_reminder',
      'Daily Report Reminder',
      channelDescription: 'Reminds employees to submit daily report',
      importance: Importance.high,
      priority: Priority.high,
    );
    const details = NotificationDetails(android: androidDetails);
    await _plugin.show(
      1,
      'WorkReport AI',
      'Aaj ki report submit karna na bhoolein! / Don\'t forget your daily report.',
      details,
    );
  }

  Future<void> showReportSubmitted(String employeeName) async {
    const androidDetails = AndroidNotificationDetails(
      'manager_alert',
      'Manager Alerts',
      channelDescription: 'Alerts when employees submit reports',
    );
    const details = NotificationDetails(android: androidDetails);
    await _plugin.show(
      2,
      'New Report Submitted',
      '$employeeName has submitted their daily report.',
      details,
    );
  }

  Future<void> showPendingReportAlert(int count) async {
    const androidDetails = AndroidNotificationDetails(
      'pending_reports',
      'Pending Reports',
      channelDescription: 'Pending report notifications',
    );
    const details = NotificationDetails(android: androidDetails);
    await _plugin.show(
      3,
      'Pending Reports',
      '$count employees have not submitted today\'s report.',
      details,
    );
  }
}
