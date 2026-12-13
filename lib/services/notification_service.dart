import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../models/task.dart';
import '../utils/format.dart';

/// Local reminders (FR8): the one device integration. No internet needed.
/// Android only; on other platforms every method quietly does nothing.
class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

  Future<void> init() async {
    if (kIsWeb || !Platform.isAndroid) return;
    tzdata.initializeTimeZones();
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    await _plugin.initialize(const InitializationSettings(android: android));
    _ready = true;
  }

  /// Android 13+ runtime permission (POST_NOTIFICATIONS).
  Future<bool> requestPermission() async {
    if (!_ready) return false;
    return await _android?.requestNotificationsPermission() ?? false;
  }

  /// Optional: lets the user allow exact alarms (Android 12+ settings page).
  Future<void> requestExactAlarms() async {
    if (!_ready) return;
    await _android?.requestExactAlarmsPermission();
  }

  Future<void> schedule(Task task) async {
    if (!_ready) return;
    await cancel(task.id);
    if (task.completed || task.reminder == ReminderOption.none) return;

    final when = task.due.subtract(task.reminder.offset);
    if (!when.isAfter(DateTime.now())) return; // reminder time already passed

    // Exact if the user allowed it, otherwise inexact (still fires, may be a few minutes late).
    final exact = await _android?.canScheduleExactNotifications() ?? false;

    await _plugin.zonedSchedule(
      task.id,
      'Task reminder: ${task.title}',
      'Due ${formatDateTime(task.due)} | ${task.category.label}',
      tz.TZDateTime.from(when, tz.UTC), // absolute moment, so the local time zone does not matter
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'taskify_reminders',
          'Task reminders',
          channelDescription: 'Reminders before a task is due',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode:
          exact ? AndroidScheduleMode.exactAllowWhileIdle : AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  Future<void> cancel(int id) async {
    if (!_ready) return;
    await _plugin.cancel(id);
  }

  Future<void> cancelAll() async {
    if (!_ready) return;
    await _plugin.cancelAll();
  }
}
