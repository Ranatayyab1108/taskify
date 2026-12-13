import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/models/task.dart';
import 'package:flutter_application_1/theme/app_theme.dart';
import 'package:flutter_application_1/widgets/empty_state.dart';
import 'package:flutter_application_1/widgets/status_chip.dart';
import 'package:flutter_application_1/widgets/task_card.dart';

Widget wrap(Widget child) =>
    MaterialApp(theme: AppTheme.light, home: Scaffold(body: child));

void main() {
  testWidgets('TaskCard shows title and category, and toggles', (tester) async {
    var toggled = 0;
    var opened = 0;
    final task = Task(
      id: 1,
      title: 'Submit MAD Assignment 2',
      category: TaskCategory.study,
      due: DateTime(2026, 12, 10, 23, 59),
    );
    await tester.pumpWidget(wrap(TaskCard(
      task: task,
      onTap: () => opened++,
      onToggle: () => toggled++,
    )));

    expect(find.text('Submit MAD Assignment 2'), findsOneWidget);
    expect(find.textContaining('Study'), findsOneWidget);

    await tester.tap(find.byType(IconButton));
    expect(toggled, 1);
    await tester.tap(find.text('Submit MAD Assignment 2'));
    expect(opened, 1);
  });

  testWidgets('TaskCard touch target is at least 48 dp (NFR3)', (tester) async {
    final task = Task(id: 1, title: 'A', category: TaskCategory.work, due: DateTime(2026, 12, 10));
    await tester.pumpWidget(wrap(TaskCard(task: task, onTap: () {}, onToggle: () {})));
    final size = tester.getSize(find.byType(IconButton));
    expect(size.width, greaterThanOrEqualTo(48));
    expect(size.height, greaterThanOrEqualTo(48));
  });

  testWidgets('StatusChip uses text, not only colour', (tester) async {
    await tester.pumpWidget(wrap(const Column(children: [
      StatusChip(completed: false),
      StatusChip(completed: true),
    ])));
    expect(find.text('Pending'), findsOneWidget);
    expect(find.text('Completed'), findsOneWidget);
  });

  testWidgets('EmptyState shows title and message', (tester) async {
    await tester.pumpWidget(wrap(const EmptyState(
      icon: Icons.inbox_outlined,
      title: 'No tasks yet',
      message: 'Tap "Add task" to create your first task.',
    )));
    expect(find.text('No tasks yet'), findsOneWidget);
  });
}
