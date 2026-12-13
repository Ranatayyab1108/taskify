import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Visual-only empty state (no tasks / no results).
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.title, required this.message});

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: AppColors.muted),
            const SizedBox(height: 16),
            Text(title, style: theme.titleMedium, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(message,
                style: theme.bodyLarge?.copyWith(color: AppColors.muted), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
