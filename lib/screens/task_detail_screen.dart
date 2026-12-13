import 'package:material_ui/material_ui.dart';

import 'package:provider/provider.dart';
import '../providers/task_provider.dart';
import '../models/task.dart';
import '../routes.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/app_button.dart';
import '../widgets/app_card.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/status_chip.dart';

/// Screen 3: Task Detail (stack screen).
class TaskDetailScreen extends StatelessWidget {
  const TaskDetailScreen({super.key, required this.taskId});

  final int taskId;

  Future<void> _delete(BuildContext context, Task task) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Delete task?',
      message: '"${task.title}" will be removed. This cannot be undone.',
      confirmLabel: 'Delete',
    );
    if (ok && context.mounted) {
      context.read<TaskProvider>().delete(task.id);
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Task deleted')));
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = context.read<TaskProvider>();
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final task = store.byId(taskId);
        if (task == null) return const Scaffold(); // deleted, screen is closing

        final theme = Theme.of(context).textTheme;
        final due = '${formatDate(task.due)}, ${formatTime(TimeOfDay.fromDateTime(task.due))}';

        return Scaffold(
          appBar: AppBar(
            title: const Text('Task Details'),
            actions: [
              IconButton(
                tooltip: 'Edit',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () =>
                    Navigator.pushNamed(context, AppRoutes.edit, arguments: task.id),
              ),
              IconButton(
                tooltip: 'Delete',
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _delete(context, task),
              ),
            ],
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.screen),
              children: [
                Text(task.title, style: theme.headlineSmall),
                const SizedBox(height: AppSpacing.unit),
                Align(alignment: Alignment.centerLeft, child: StatusChip(completed: task.completed)),
                const SizedBox(height: AppSpacing.screen),
                AppCard(
                  child: Column(
                    children: [
                      _InfoRow(icon: task.category.icon, label: 'Category', value: task.category.label),
                      _InfoRow(icon: Icons.event_outlined, label: 'Due', value: due),
                      _InfoRow(
                          icon: Icons.notifications_outlined,
                          label: 'Reminder',
                          value: task.reminder.label),
                      _InfoRow(
                          icon: Icons.history_outlined,
                          label: 'Created',
                          value: formatDate(task.createdAt)),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.screen),
                Text('Notes', style: theme.titleMedium),
                const SizedBox(height: AppSpacing.unit),
                AppCard(
                  child: Text(
                    task.notes.isEmpty ? 'No notes added.' : task.notes,
                    style: theme.bodyLarge?.copyWith(
                        color: task.notes.isEmpty ? AppColors.muted : AppColors.text),
                  ),
                ),
                const SizedBox(height: 24),
                AppButton(
                  label: task.completed ? 'MARK AS PENDING' : 'MARK AS COMPLETED',
                  icon: task.completed ? Icons.undo : Icons.check_circle_outline,
                  onPressed: () {
                    store.toggle(task.id);
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text(task.completed
                            ? 'Marked as completed'
                            : 'Marked as pending')));
                  },
                ),
                const SizedBox(height: 12),
                AppButton(
                  label: 'DELETE TASK',
                  type: AppButtonType.destructive,
                  icon: Icons.delete_outline,
                  onPressed: () => _delete(context, task),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.unit),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.primary),
          const SizedBox(width: 12),
          SizedBox(width: 88, child: Text(label, style: theme.bodyLarge?.copyWith(color: AppColors.muted))),
          Expanded(
            child: Text(value, style: theme.bodyLarge?.copyWith(fontWeight: FontWeight.w500)),
          ),
        ],
      ),
    );
  }
}
