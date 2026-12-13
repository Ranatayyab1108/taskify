import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/task.dart';

/// Local SQLite storage (FR10). Works fully offline.
class TaskDatabase {
  TaskDatabase._();
  static final TaskDatabase instance = TaskDatabase._();

  Database? _db;

  Future<Database> get _database async => _db ??= await _open();

  Future<Database> _open() async {
    final dir = await getDatabasesPath();
    return openDatabase(
      p.join(dir, 'taskify.db'),
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE tasks(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            category TEXT NOT NULL,
            due INTEGER NOT NULL,
            notes TEXT NOT NULL DEFAULT '',
            reminder TEXT NOT NULL,
            completed INTEGER NOT NULL DEFAULT 0,
            created_at INTEGER NOT NULL,
            completed_at INTEGER
          )
        ''');
        // First launch only: a few sample tasks so the app is not empty.
        for (final t in sampleTasks()) {
          await db.insert('tasks', t.toMap());
        }
      },
    );
  }

  Future<List<Task>> all() async {
    final db = await _database;
    final rows = await db.query('tasks', orderBy: 'due ASC');
    return rows.map(Task.fromMap).toList();
  }

  Future<int> insert(Task t) async {
    final db = await _database;
    return db.insert('tasks', t.toMap());
  }

  Future<void> update(Task t) async {
    final db = await _database;
    await db.update('tasks', t.toMap(), where: 'id = ?', whereArgs: [t.id]);
  }

  Future<void> delete(int id) async {
    final db = await _database;
    await db.delete('tasks', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> deleteCompleted() async {
    final db = await _database;
    await db.delete('tasks', where: 'completed = 1');
  }
}

List<Task> sampleTasks() {
  final now = DateTime.now();
  DateTime at(int days, int h, int m) {
    final d = now.add(Duration(days: days));
    return DateTime(d.year, d.month, d.day, h, m);
  }

  return [
    Task(
      title: 'Submit MAD Assignment 2',
      category: TaskCategory.study,
      due: at(0, 23, 59),
      notes: 'Report PDF + GitHub link + screen recording.\nSubmit via MS Teams.',
    ),
    Task(
      title: 'Buy lab notebook',
      category: TaskCategory.personal,
      due: at(1, 17, 0),
      reminder: ReminderOption.min15,
    ),
    Task(
      title: 'Team meeting - FYP',
      category: TaskCategory.work,
      due: at(2, 10, 0),
      notes: 'Discuss milestones with supervisor.',
    ),
    Task(
      title: 'Assignment survey form',
      category: TaskCategory.study,
      due: at(3, 12, 0),
      reminder: ReminderOption.day1,
    ),
    Task(
      title: 'Read Chapter 5',
      category: TaskCategory.study,
      due: at(-1, 20, 0),
      notes: 'Chapter 5 exercises 1-4',
      completed: true,
      completedAt: at(-1, 19, 0),
    ),
    Task(
      title: 'Pay hostel fee',
      category: TaskCategory.personal,
      due: at(-2, 15, 0),
      completed: true,
      completedAt: at(-2, 14, 0),
    ),
    Task(
      title: 'Weekly report',
      category: TaskCategory.work,
      due: at(-3, 17, 0),
      completed: true,
      completedAt: at(-3, 16, 0),
    ),
    Task(
      title: 'Lab quiz revision',
      category: TaskCategory.study,
      due: at(-4, 9, 0),
      completed: true,
      completedAt: at(-4, 8, 0),
    ),
  ];
}
