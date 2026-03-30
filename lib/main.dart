import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'models/task_model.dart';
import 'viewmodels/task_viewmodel.dart';
import 'views/task_list_view.dart';
import 'views/task_form_view.dart';
import 'utils/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  Hive.registerAdapter(TaskStatusAdapter());
  Hive.registerAdapter(TaskModelAdapter());
  
  // Open the tasks box (database)
  await Hive.openBox<TaskModel>('tasks_box');
  
  // Run the app with Provider state management
  runApp(const TaskManagerApp());
}

// Root widget of the application
// Sets up the theme and routing for the entire app
class TaskManagerApp extends StatelessWidget {
  const TaskManagerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      // Create and provide the TaskViewModel instance
      create: (context) => TaskViewModel(),
      child: MaterialApp(
        // Use modern Material 3 design with custom theme
        title: 'Task Manager',
        theme: AppTheme.lightTheme,
        debugShowCheckedModeBanner: false,
        
        // Set up app routing
        initialRoute: '/',
        routes: {
          '/': (context) => const TaskListView(),
          '/task_form': (context) => const TaskFormView(),
        },
      ),
    );
  }
}
