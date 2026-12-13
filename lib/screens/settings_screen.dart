import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/task.dart';
import '../providers/settings_provider.dart';
import '../providers/task_provider.dart';
import '../services/notification_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_card.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/settings_tile.dart';

/// Screen 6: Settings (tab screen). Values are saved on the device.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<T?> _pick<T>(
    BuildContext context, {
    required String title,
    required List<T> options,
    required T current,
    required String Function(T) labelOf,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      backgroundColor: Colors.white,
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(AppSpacing.screen),
                child: Text(title, style: Theme.of(ctx).textTheme.titleMedium),
              ),
              for (final o in options)
                ListTile(
                  title: Text(labelOf(o)),
                  trailing: o == current ? const Icon(Icons.check, color: AppColors.primary) : null,
                  onTap: () => Navigator.pop(ctx, o),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context, String text) => Padding(
        padding: const EdgeInsets.only(top: AppSpacing.screen, bottom: AppSpacing.unit),
        child: Text(text, style: Theme.of(context).textTheme.titleMedium),
      );

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.screen, 0, AppSpacing.screen, AppSpacing.screen),
        children: [
          _header(context, 'Notifications'),
          AppCard(
            padding: EdgeInsets.zero,
            child: SwitchListTile(
              title: const Text('Reminders for pending tasks'),
              subtitle: Text(settings.remindersEnabled ? 'Enabled' : 'Disabled',
                  style: Theme.of(context).textTheme.bodySmall),
              value: settings.remindersEnabled,
              onChanged: settings.setReminders,
            ),
          ),
          const SizedBox(height: AppSpacing.unit),
          SettingsTile(
            title: 'Default reminder',
            subtitle: settings.defaultReminder.label,
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              final r = await _pick<ReminderOption>(
                context,
                title: 'Default reminder',
                options: ReminderOption.values,
                current: settings.defaultReminder,
                labelOf: (o) => o.label,
              );
              if (r != null) settings.setDefaultReminder(r);
            },
          ),
          SettingsTile(
            title: 'Default category',
            subtitle: settings.defaultCategory.label,
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              final c = await _pick<TaskCategory>(
                context,
                title: 'Default category',
                options: TaskCategory.values,
                current: settings.defaultCategory,
                labelOf: (o) => o.label,
              );
              if (c != null) settings.setDefaultCategory(c);
            },
          ),
          SettingsTile(
            title: 'Exact reminder timing',
            subtitle: 'Android: allow "Alarms & reminders" so reminders fire on time',
            trailing: const Icon(Icons.chevron_right),
            onTap: () => NotificationService.instance.requestExactAlarms(),
          ),
          _header(context, 'Data'),
          SettingsTile(
            title: 'Clear completed tasks',
            subtitle: 'Delete all done tasks',
            trailing: const Icon(Icons.delete_outline, color: AppColors.danger),
            onTap: () async {
              final tasks = context.read<TaskProvider>();
              final messenger = ScaffoldMessenger.of(context);
              final ok = await showConfirmDialog(
                context,
                title: 'Clear completed tasks?',
                message: 'All completed tasks will be removed.',
                confirmLabel: 'Clear',
              );
              if (ok) {
                await tasks.clearCompleted();
                messenger.showSnackBar(const SnackBar(content: Text('Completed tasks cleared')));
              }
            },
          ),
          _header(context, 'About'),
          SettingsTile(
            title: 'About Taskify',
            subtitle: 'Version 1.0 - Group project',
            trailing: const Icon(Icons.chevron_right),
            onTap: () => showAboutDialog(
              context: context,
              applicationName: 'Taskify',
              applicationVersion: '1.0.0',
              children: const [
                Text('Offline daily task planner. Mobile Application Development group project.'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
