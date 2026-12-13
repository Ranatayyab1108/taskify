import 'package:material_ui/material_ui.dart';

import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';
import '../providers/task_provider.dart';
import '../models/task.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/app_button.dart';
import '../widgets/app_dropdown.dart';
import '../widgets/app_text_field.dart';

/// Screen 2: Add / Edit Task (form). Pass [taskId] to edit.
/// Saves to SQLite through TaskProvider and schedules the reminder.
class AddEditTaskScreen extends StatefulWidget {
  const AddEditTaskScreen({super.key, this.taskId});

  final int? taskId;

  @override
  State<AddEditTaskScreen> createState() => _AddEditTaskScreenState();
}

class _AddEditTaskScreenState extends State<AddEditTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleC = TextEditingController();
  final _notesC = TextEditingController();
  final _dateC = TextEditingController();
  final _timeC = TextEditingController();

  TaskCategory _category = TaskCategory.study;
  ReminderOption _reminder = ReminderOption.hour1;
  DateTime? _date;
  TimeOfDay _time = const TimeOfDay(hour: 9, minute: 0);
  Task? _editing;

  bool get _isEdit => _editing != null;

  @override
  void initState() {
    super.initState();
    final id = widget.taskId;
    if (id != null) _editing = context.read<TaskProvider>().byId(id);
    final t = _editing;
    if (t != null) {
      _titleC.text = t.title;
      _notesC.text = t.notes;
      _category = t.category;
      _reminder = t.reminder;
      _date = DateTime(t.due.year, t.due.month, t.due.day);
      _time = TimeOfDay.fromDateTime(t.due);
    }
    if (t == null) {
      final s = context.read<SettingsProvider>();
      _category = s.defaultCategory;
      _reminder = s.defaultReminder;
    }
    _dateC.text = _date == null ? '' : formatDate(_date!);
    _timeC.text = formatTime(_time);
  }

  @override
  void dispose() {
    _titleC.dispose();
    _notesC.dispose();
    _dateC.dispose();
    _timeC.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) {
      setState(() {
        _date = picked;
        _dateC.text = formatDate(picked);
      });
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _time);
    if (picked != null) {
      setState(() {
        _time = picked;
        _timeC.text = formatTime(picked);
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final due = DateTime(_date!.year, _date!.month, _date!.day, _time.hour, _time.minute);
    final provider = context.read<TaskProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final t = _editing;
    if (t != null) {
      t
        ..title = _titleC.text.trim()
        ..category = _category
        ..due = due
        ..reminder = _reminder
        ..notes = _notesC.text.trim();
      await provider.update(t);
    } else {
      await provider.add(Task(
        title: _titleC.text.trim(),
        category: _category,
        due: due,
        reminder: _reminder,
        notes: _notesC.text.trim(),
      ));
    }
    messenger.showSnackBar(SnackBar(content: Text(_isEdit ? 'Task updated' : 'Task added')));
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          tooltip: 'Cancel',
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(_isEdit ? 'Edit Task' : 'Add Task'),
        actions: [
          TextButton(
            onPressed: _save,
            style: TextButton.styleFrom(
              foregroundColor: Colors.white,
              minimumSize: const Size(AppSpacing.minTouch, AppSpacing.minTouch),
            ),
            child: const Text('Save', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.screen),
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(
                  label: 'Title *',
                  hint: 'e.g. Read Chapter 5 - Flutter',
                  controller: _titleC,
                  textInputAction: TextInputAction.next,
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Title is required' : null,
                ),
                const SizedBox(height: AppSpacing.screen),
                AppDropdown<TaskCategory>(
                  label: 'Category',
                  value: _category,
                  items: TaskCategory.values,
                  labelOf: (c) => c.label,
                  onChanged: (c) => setState(() => _category = c),
                ),
                const SizedBox(height: AppSpacing.screen),
                AppTextField(
                  label: 'Due date *',
                  controller: _dateC,
                  readOnly: true,
                  onTap: _pickDate,
                  suffixIcon: const Icon(Icons.calendar_today_outlined),
                  validator: (v) =>
                      (v == null || v.isEmpty) ? 'Please choose a due date' : null,
                ),
                const SizedBox(height: AppSpacing.screen),
                AppTextField(
                  label: 'Due time',
                  controller: _timeC,
                  readOnly: true,
                  onTap: _pickTime,
                  suffixIcon: const Icon(Icons.schedule_outlined),
                ),
                const SizedBox(height: AppSpacing.screen),
                AppDropdown<ReminderOption>(
                  label: 'Remind me',
                  value: _reminder,
                  items: ReminderOption.values,
                  labelOf: (r) => r.label,
                  onChanged: (r) => setState(() => _reminder = r),
                ),
                const SizedBox(height: AppSpacing.screen),
                AppTextField(
                  label: 'Notes (optional)',
                  controller: _notesC,
                  maxLines: 4,
                ),
                const SizedBox(height: 24),
                AppButton(label: 'SAVE TASK', onPressed: _save),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
