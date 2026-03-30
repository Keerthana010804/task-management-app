import 'package:hive/hive.dart';
import '../models/task_model.dart';

// HiveService: Manages local database operations for tasks
// Provides clean abstraction for Hive database interactions
class HiveService {
  static const String _tasksBoxName = 'tasks_box';
  Box<TaskModel>? _tasksBox;

  // Initialize the Hive database and open the tasks box
  Future<void> init() async {
    try {
      if (!Hive.isAdapterRegistered(0)) {
        Hive.registerAdapter(TaskStatusAdapter());
      }
      if (!Hive.isAdapterRegistered(1)) {
        Hive.registerAdapter(TaskModelAdapter());
      }

      _tasksBox = await Hive.openBox<TaskModel>(_tasksBoxName);
    } catch (e) {
      throw Exception('Failed to initialize Hive database: $e');
    }
  }

  // Get all tasks from the database
  List<TaskModel> getTasks() {
    try {
      return _tasksBox?.values.toList() ?? [];
    } catch (e) {
      return [];
    }
  }

  // Add a new task to the database
  Future<void> addTask(TaskModel task) async {
    try {
      await _tasksBox?.add(task);
    } catch (e) {
      throw Exception('Failed to add task: $e');
    }
  }

  // Get a specific task by index
  TaskModel? getTask(int index) {
    try {
      return _tasksBox?.getAt(index);
    } catch (e) {
      return null;
    }
  }

  // Update an existing task by index
  Future<bool> updateTask(int index, TaskModel task) async {
    try {
      if (_tasksBox != null && index >= 0 && index < _tasksBox!.length) {
        await _tasksBox!.putAt(index, task);
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  // Delete a task by index
  Future<bool> deleteTask(int index) async {
    try {
      if (_tasksBox != null && index >= 0 && index < _tasksBox!.length) {
        await _tasksBox!.deleteAt(index);
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  // Clear all tasks from the database
  Future<void> clearAllTasks() async {
    try {
      await _tasksBox?.clear();
    } catch (e) {
      throw Exception('Failed to clear tasks: $e');
    }
  }

  // Get the total number of tasks
  int get taskCount {
    try {
      return _tasksBox?.length ?? 0;
    } catch (e) {
      return 0;
    }
  }

  // Close the database connection
  Future<void> close() async {
    try {
      await _tasksBox?.close();
    } catch (e) {
      // Handle closing errors silently
    }
  }
}
