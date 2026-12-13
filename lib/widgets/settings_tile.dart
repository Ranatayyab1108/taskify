import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_card.dart';

/// Card-style row for the Settings screen.
class SettingsTile extends StatelessWidget {
  const SettingsTile({super.key, required this.title, this.subtitle, this.trailing, this.onTap});

  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.unit),
      child: AppCard(
        padding: EdgeInsets.zero,
        child: ListTile(
          title: Text(title, style: Theme.of(context).textTheme.bodyLarge),
          subtitle: subtitle == null
              ? null
              : Text(subtitle!, style: Theme.of(context).textTheme.bodySmall),
          trailing: trailing,
          onTap: onTap,
        ),
      ),
    );
  }
}
