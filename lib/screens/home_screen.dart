import 'package:material_ui/material_ui.dart';

import 'package:provider/provider.dart';
import '../providers/task_provider.dart';
import '../models/task.dart';
import '../routes.dart';
import '../theme/app_theme.dart';
import '../widgets/category_chips.dart';
import '../widgets/empty_state.dart';
import '../widgets/task_card.dart';

/// Screen 1: Home / Task List.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  TaskCategory? _category;
  SortOption _sort = SortOption.dueDate;

  @override
  Widget build(BuildContext context) {
    final store = context.read<TaskProvider>();
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final tasks = filterTasks(store.all, category: _category)
          ..sort((a, b) {
            if (a.completed != b.completed) return a.completed ? 1 : -1;
            return _sort == SortOption.dueDate
                ? a.due.compareTo(b.due)
                : a.title.toLowerCase().compareTo(b.title.toLowerCase());
          });

        return Scaffold(
          appBar: AppBar(
            toolbarHeight: 72,
            actions: [
              PopupMenuButton<SortOption>(
                tooltip: 'Sort tasks',
                icon: const Icon(Icons.sort),
                initialValue: _sort,
                onSelected: (v) => setState(() => _sort = v),
                itemBuilder: (_) => [
                  for (final o in SortOption.values)
                    PopupMenuItem(value: o, child: Text('Sort by ${o.label.toLowerCase()}')),
                ],
              ),
            ],
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Taskify', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                Text('Today: ${store.pendingCount} pending', style: const TextStyle(fontSize: 12)),
              ],
            ),
          ),
          body: Column(
            children: [
              const SizedBox(height: AppSpacing.unit),
              CategoryChips(
                selected: _category,
                onSelected: (c) => setState(() => _category = c),
              ),
              Expanded(
                child: tasks.isEmpty
                    ? const EmptyState(
                        icon: Icons.inbox_outlined,
                        title: 'No tasks yet',
                        message: 'Tap "Add task" to create your first task.',
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(
                            AppSpacing.screen, AppSpacing.unit, AppSpacing.screen, 88),
                        itemCount: tasks.length,
                        itemBuilder: (context, i) {
                          final t = tasks[i];
                          return TaskCard(
                            task: t,
                            onTap: () =>
                                Navigator.pushNamed(context, AppRoutes.detail, arguments: t.id),
                            onToggle: () => store.toggle(t.id),
                          );
                        },
                      ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            heroTag: 'add_task_fab',
            onPressed: () => Navigator.pushNamed(context, AppRoutes.add),
            icon: const Icon(Icons.add),
            label: const Text('Add task'),
          ),
        );
      },
    );
  }
}
