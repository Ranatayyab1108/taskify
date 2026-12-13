import 'package:material_ui/material_ui.dart';

enum TaskCategory {
  study('Study', Icons.menu_book_outlined),
  personal('Personal', Icons.person_outline),
  work('Work', Icons.work_outline);

  const TaskCategory(this.label, this.icon);
  final String label;
  final IconData icon;
}

enum ReminderOption {
  none('No reminder', Duration.zero),
  atTime('At due time', Duration.zero),
  min15('15 minutes before', Duration(minutes: 15)),
  hour1('1 hour before', Duration(hours: 1)),
  day1('1 day before', Duration(days: 1));

  const ReminderOption(this.label, this.offset);
  final String label;
  final Duration offset;
}

enum SortOption {
  dueDate('Due date'),
  title('Title');

  const SortOption(this.label);
  final String label;
}

class Task {
  Task({
    this.id = 0,
    required this.title,
    required this.category,
    required this.due,
    this.notes = '',
    this.reminder = ReminderOption.hour1,
    this.completed = false,
    DateTime? createdAt,
    this.completedAt,
  }) : createdAt = createdAt ?? DateTime.now();

  int id; // 0 = not saved yet; set by the database on insert
  String title;
  TaskCategory category;
  DateTime due;
  String notes;
  ReminderOption reminder;
  bool completed;
  final DateTime createdAt;
  DateTime? completedAt;

  Map<String, Object?> toMap() => {
        if (id != 0) 'id': id,
        'title': title,
        'category': category.name,
        'due': due.millisecondsSinceEpoch,
        'notes': notes,
        'reminder': reminder.name,
        'completed': completed ? 1 : 0,
        'created_at': createdAt.millisecondsSinceEpoch,
        'completed_at': completedAt?.millisecondsSinceEpoch,
      };

  factory Task.fromMap(Map<String, Object?> m) => Task(
        id: m['id'] as int,
        title: m['title'] as String,
        category: TaskCategory.values.byName(m['category'] as String),
        due: DateTime.fromMillisecondsSinceEpoch(m['due'] as int),
        notes: (m['notes'] as String?) ?? '',
        reminder: ReminderOption.values.byName(m['reminder'] as String),
        completed: (m['completed'] as int) == 1,
        createdAt: DateTime.fromMillisecondsSinceEpoch(m['created_at'] as int),
        completedAt: m['completed_at'] == null
            ? null
            : DateTime.fromMillisecondsSinceEpoch(m['completed_at'] as int),
      );
}
