import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Pending (amber accent) / Completed (green) - shown with icon AND text.
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.completed});

  final bool completed;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: completed ? AppColors.completedBg : AppColors.accent,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            completed ? Icons.check_circle_outline : Icons.schedule_outlined,
            size: 16,
            color: AppColors.text,
          ),
          const SizedBox(width: 4),
          Text(
            completed ? 'Completed' : 'Pending',
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.text),
          ),
        ],
      ),
    );
  }
}
