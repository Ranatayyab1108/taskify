import 'package:material_ui/material_ui.dart';

import 'package:provider/provider.dart';
import '../providers/task_provider.dart';
import '../routes.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/task_card.dart';

/// Screen 5: Completed tasks (tab screen).
class CompletedScreen extends StatelessWidget {
  const CompletedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.read<TaskProvider>();
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final done = store.completed
          ..sort((a, b) => (b.completedAt ?? b.due).compareTo(a.completedAt ?? a.due));

        return Scaffold(
          appBar: AppBar(title: const Text('Completed')),
          body: done.isEmpty
              ? const EmptyState(
                  icon: Icons.task_alt_outlined,
                  title: 'Nothing completed yet',
                  message: 'Tasks you finish will appear here.',
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(AppSpacing.screen),
                      child: Text('${done.length} tasks completed',
                          style: Theme.of(context).textTheme.titleMedium),
                    ),
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.fromLTRB(
                            AppSpacing.screen, 0, AppSpacing.screen, AppSpacing.screen),
                        itemCount: done.length,
                        itemBuilder: (context, i) {
                          final t = done[i];
                          return TaskCard(
                            task: t,
                            onTap: () =>
                                Navigator.pushNamed(context, AppRoutes.detail, arguments: t.id),
                            onToggle: () => store.toggle(t.id), // tap = mark pending again
                          );
                        },
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }
}
