import 'package:material_ui/material_ui.dart';

import 'screens/add_edit_task_screen.dart';
import 'screens/main_shell.dart';
import 'screens/task_detail_screen.dart';

/// Stack navigation. Tab navigation lives in MainShell.
class AppRoutes {
  static const home = '/';
  static const add = '/add';
  static const edit = '/edit'; // arguments: task id (int)
  static const detail = '/detail'; // arguments: task id (int)

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case add:
        return MaterialPageRoute(settings: settings, builder: (_) => const AddEditTaskScreen());
      case edit:
        final id = settings.arguments as int;
        return MaterialPageRoute(settings: settings, builder: (_) => AddEditTaskScreen(taskId: id));
      case detail:
        final id = settings.arguments as int;
        return MaterialPageRoute(settings: settings, builder: (_) => TaskDetailScreen(taskId: id));
      case home:
      default:
        return MaterialPageRoute(settings: settings, builder: (_) => const MainShell());
    }
  }
}
