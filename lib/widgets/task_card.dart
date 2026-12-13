import 'package:material_ui/material_ui.dart';

import '../models/task.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import 'app_card.dart';

/// One task per card, checkbox on the left. Used on Home, Search and Completed.
class TaskCard extends StatelessWidget {
  const TaskCard({super.key, required this.task, required this.onTap, required this.onToggle});

  final Task task;
  final VoidCallback onTap;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final done = task.completed;
    final theme = Theme.of(context).textTheme;
    final when = done
        ? 'Done ${formatShortDate(task.completedAt ?? task.due)}'
        : 'Due ${formatDateTime(task.due)}';

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.unit),
      child: AppCard(
        onTap: onTap,
        // The 48 dp checkbox button supplies the rest of the left padding.
        padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
        child: Row(
          children: [
            IconButton(
              onPressed: onToggle,
              tooltip: done ? 'Mark as pending' : 'Mark as completed',
              icon: Icon(
                done ? Icons.check_circle : Icons.radio_button_unchecked_outlined,
                color: done ? AppColors.success : AppColors.muted,
              ),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.titleMedium?.copyWith(
                      decoration: done ? TextDecoration.lineThrough : null,
                      color: done ? AppColors.muted : AppColors.text,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(task.category.icon, size: 16, color: AppColors.muted),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          '$when | ${task.category.label}',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
