import 'package:material_ui/material_ui.dart';

import '../models/task.dart';
import '../theme/app_theme.dart';

/// Horizontal filter chips: All / Study / Personal / Work. null = All.
class CategoryChips extends StatelessWidget {
  const CategoryChips({super.key, required this.selected, required this.onSelected});

  final TaskCategory? selected;
  final ValueChanged<TaskCategory?> onSelected;

  Widget _chip(String label, bool isSelected, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(right: AppSpacing.unit),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        showCheckmark: false,
        selectedColor: AppColors.primary,
        backgroundColor: Colors.white,
        side: const BorderSide(color: AppColors.border),
        labelStyle: TextStyle(
          fontSize: 16,
          color: isSelected ? Colors.white : AppColors.text,
        ),
        onSelected: (_) => onTap(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppSpacing.minTouch,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
        children: [
          _chip('All', selected == null, () => onSelected(null)),
          for (final c in TaskCategory.values)
            _chip(c.label, selected == c, () => onSelected(c)),
        ],
      ),
    );
  }
}
