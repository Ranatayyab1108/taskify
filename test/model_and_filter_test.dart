import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/models/task.dart';
import 'package:flutter_application_1/providers/task_provider.dart';
import 'package:flutter_application_1/utils/format.dart';

void main() {
  final tasks = [
    Task(id: 1, title: 'Submit MAD Assignment', category: TaskCategory.study, due: DateTime(2026, 12, 10, 23, 59)),
    Task(id: 2, title: 'Buy lab notebook', category: TaskCategory.personal, due: DateTime(2026, 12, 11, 17)),
    Task(id: 3, title: 'Team meeting', category: TaskCategory.work, due: DateTime(2026, 12, 12, 10)),
  ];

  test('search matches title, ignoring case (FR6)', () {
    expect(filterTasks(tasks, query: 'ASSIGN').map((t) => t.id), [1]);
    expect(filterTasks(tasks, query: '  ').length, 3);
    expect(filterTasks(tasks, query: 'zzz'), isEmpty);
  });

  test('category filter (FR7)', () {
    expect(filterTasks(tasks, category: TaskCategory.work).single.id, 3);
    expect(filterTasks(tasks, query: 'lab', category: TaskCategory.study), isEmpty);
  });

  test('Task survives a toMap / fromMap round trip (FR10)', () {
    final t = Task(
      id: 7,
      title: 'Read Chapter 5',
      category: TaskCategory.study,
      due: DateTime(2026, 12, 15, 9, 30),
      notes: 'Exercises 1-4',
      reminder: ReminderOption.min15,
      completed: true,
      completedAt: DateTime(2026, 12, 14),
    );
    final back = Task.fromMap(t.toMap());
    expect(back.id, 7);
    expect(back.title, 'Read Chapter 5');
    expect(back.category, TaskCategory.study);
    expect(back.due, t.due);
    expect(back.reminder, ReminderOption.min15);
    expect(back.completed, isTrue);
    expect(back.completedAt, t.completedAt);
  });

  test('new task has no id in its map so SQLite can assign one', () {
    final t = Task(title: 'x', category: TaskCategory.work, due: DateTime(2026, 12, 1));
    expect(t.toMap().containsKey('id'), isFalse);
  });

  test('time and date formatting', () {
    expect(formatTime(const TimeOfDay(hour: 0, minute: 5)), '12:05 AM');
    expect(formatTime(const TimeOfDay(hour: 23, minute: 59)), '11:59 PM');
    expect(formatDate(DateTime(2026, 12, 10)), '10 Dec 2026');
  });

  test('reminder offsets', () {
    expect(ReminderOption.hour1.offset, const Duration(hours: 1));
    expect(ReminderOption.none.label, 'No reminder');
  });
}
