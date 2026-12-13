import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/task.dart';

/// Settings screen values, saved on the device.
class SettingsProvider extends ChangeNotifier {
  bool remindersEnabled = true;
  ReminderOption defaultReminder = ReminderOption.hour1;
  TaskCategory defaultCategory = TaskCategory.study;

  /// Set by main(): re-plans or cancels all reminders when the switch changes.
  VoidCallback? onRemindersChanged;

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    remindersEnabled = p.getBool('reminders') ?? true;
    defaultReminder = ReminderOption.values.byName(p.getString('defaultReminder') ?? 'hour1');
    defaultCategory = TaskCategory.values.byName(p.getString('defaultCategory') ?? 'study');
  }

  Future<void> setReminders(bool value) async {
    remindersEnabled = value;
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    await p.setBool('reminders', value);
    onRemindersChanged?.call();
  }

  Future<void> setDefaultReminder(ReminderOption value) async {
    defaultReminder = value;
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    await p.setString('defaultReminder', value.name);
  }

  Future<void> setDefaultCategory(TaskCategory value) async {
    defaultCategory = value;
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    await p.setString('defaultCategory', value.name);
  }
}
