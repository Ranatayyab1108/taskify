import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

enum AppButtonType { primary, destructive }

/// Full-width 48 dp button. Primary = filled; destructive = outlined red.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.type = AppButtonType.primary,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonType type;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final content = icon == null
        ? Text(label)
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [Icon(icon, size: 24), const SizedBox(width: 8), Flexible(child: Text(label))],
          );

    return SizedBox(
      width: double.infinity,
      height: AppSpacing.minTouch,
      child: type == AppButtonType.primary
          ? FilledButton(onPressed: onPressed, child: content)
          : OutlinedButton(
              onPressed: onPressed,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.danger,
                side: const BorderSide(color: AppColors.danger),
              ),
              child: content,
            ),
    );
  }
}
