import 'package:material_ui/material_ui.dart';

import 'package:provider/provider.dart';
import '../providers/task_provider.dart';
import '../models/task.dart';
import '../routes.dart';
import '../theme/app_theme.dart';
import '../widgets/app_dropdown.dart';
import '../widgets/app_text_field.dart';
import '../widgets/category_chips.dart';
import '../widgets/empty_state.dart';
import '../widgets/task_card.dart';

/// Screen 4: Search & Filter (tab screen).
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();
  String _query = '';
  TaskCategory? _category;
  SortOption _sort = SortOption.dueDate;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.read<TaskProvider>();
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final results = filterTasks(store.all, query: _query, category: _category)
          ..sort(_sort == SortOption.dueDate
              ? (a, b) => a.due.compareTo(b.due)
              : (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));

        return Scaffold(
          appBar: AppBar(title: const Text('Search')),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(AppSpacing.screen),
                child: AppTextField(
                  label: 'Search by title',
                  controller: _controller,
                  prefixIcon: const Icon(Icons.search_outlined),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Clear',
                          icon: const Icon(Icons.close),
                          onPressed: () {
                            _controller.clear();
                            setState(() => _query = '');
                          },
                        ),
                  onChanged: (v) => setState(() => _query = v),
                ),
              ),
              CategoryChips(
                selected: _category,
                onSelected: (c) => setState(() => _category = c),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.screen),
                child: Row(
                  children: [
                    Expanded(
                      child: AppDropdown<SortOption>(
                        label: 'Sort by',
                        value: _sort,
                        items: SortOption.values,
                        labelOf: (s) => s.label,
                        onChanged: (s) => setState(() => _sort = s),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.screen),
                    Text('${results.length} results', style: Theme.of(context).textTheme.bodyLarge),
                  ],
                ),
              ),
              Expanded(
                child: results.isEmpty
                    ? const EmptyState(
                        icon: Icons.search_off_outlined,
                        title: 'No matching tasks',
                        message: 'Try a different word or choose another category.',
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(
                            AppSpacing.screen, 0, AppSpacing.screen, AppSpacing.screen),
                        itemCount: results.length,
                        itemBuilder: (context, i) {
                          final t = results[i];
                          return TaskCard(
                            task: t,
                            onTap: () =>
                                Navigator.pushNamed(context, AppRoutes.detail, arguments: t.id),
                            onToggle: () => store.toggle(t.id),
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
