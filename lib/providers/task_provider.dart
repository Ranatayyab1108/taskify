import 'package:flutter/foundation.dart';

import '../data/task_database.dart';
import '../models/task.dart';
import '../services/notification_service.dart';

/// State for all tasks (Provider). Talks to SQLite and schedules reminders.
class TaskProvider extends ChangeNotifier {
  TaskProvider({required this.remindersEnabled});

  final bool Function() remindersEnabled;
  final TaskDatabase _db = TaskDatabase.instance;
  final NotificationService _notifications = NotificationService.instance;

  List<Task> _tasks = [];

  List<Task> get all => List.unmodifiable(_tasks);
  List<Task> get completed => _tasks.where((t) => t.completed).toList();
  int get pendingCount => _tasks.where((t) => !t.completed).length;

  Task? byId(int id) {
    for (final t in _tasks) {
      if (t.id == id) return t;
    }
    return null;
  }

  Future<void> load() async {
    _tasks = await _db.all();
    await rescheduleAll();
    notifyListeners();
  }

  Future<void> rescheduleAll() async {
    await _notifications.cancelAll();
    if (!remindersEnabled()) return;
    for (final t in _tasks) {
      await _notifications.schedule(t);
    }
  }

  Future<void> add(Task task) async {
    task.id = await _db.insert(task);
    _tasks.add(task);
    notifyListeners();
    await _syncReminder(task);
  }

  /// Call after changing a task object in place.
  Future<void> update(Task task) async {
    await _db.update(task);
    notifyListeners();
    await _syncReminder(task);
  }

  Future<void> delete(int id) async {
    _tasks.removeWhere((t) => t.id == id);
    notifyListeners();
    await _db.delete(id);
    await _notifications.cancel(id);
  }

  Future<void> toggle(int id) async {
    final t = byId(id);
    if (t == null) return;
    t.completed = !t.completed;
    t.completedAt = t.completed ? DateTime.now() : null;
    notifyListeners(); // update the screen first, then save
    await _db.update(t);
    await _syncReminder(t);
  }

  Future<void> clearCompleted() async {
    final ids = _tasks.where((t) => t.completed).map((t) => t.id).toList();
    _tasks.removeWhere((t) => t.completed);
    notifyListeners();
    await _db.deleteCompleted();
    for (final id in ids) {
      await _notifications.cancel(id);
    }
  }

  Future<void> _syncReminder(Task t) async {
    if (remindersEnabled()) {
      await _notifications.schedule(t);
    } else {
      await _notifications.cancel(t.id);
    }
  }
}

/// Search + category filter (FR6, FR7).
List<Task> filterTasks(Iterable<Task> source, {String query = '', TaskCategory? category}) {
  final q = query.trim().toLowerCase();
  return source
      .where((t) =>
          (category == null || t.category == category) &&
          (q.isEmpty || t.title.toLowerCase().contains(q)))
      .toList();
}
