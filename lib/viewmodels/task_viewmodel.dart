import 'package:flutter/material.dart';
import 'dart:async';
import '../models/task_model.dart';
import '../services/hive_service.dart';

class TaskViewModel extends ChangeNotifier {
  late HiveService _hiveService;
  List<TaskModel> _tasks = [];
  bool _isLoading = false;
  String _searchQuery = '';
  TaskStatus? _selectedFilter;
  Timer? _debounce;

  TaskViewModel() {
    _initializeAndLoadTasks();
  }

  Future<void> _initializeAndLoadTasks() async {
    try {
      _hiveService = HiveService();
      await _hiveService.init();
      await _loadTasks();
    } catch (e) {
      // Handle initialization errors silently
    }
  }

  // Getters for UI access
  List<TaskModel> get tasks => _tasks;
  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;
  TaskStatus? get statusFilter => _selectedFilter;

  // Getter that returns filtered tasks based on search and filter
  List<TaskModel> get filteredTasks {
    List<TaskModel> result = List.from(_tasks);

    if (_searchQuery.isNotEmpty) {
      final searchLower = _searchQuery.toLowerCase();
      result = result.where((task) => 
        task.title.toLowerCase().contains(searchLower)
      ).toList();
      if (result.isEmpty) {
        result = _findSimilarTasks(searchLower);
      }
    }
    if (_selectedFilter != null) {
      result = result.where((task) => task.status == _selectedFilter).toList();
    }

    return result;
  }

  // Find tasks with similar titles when no exact matches found
  List<TaskModel> _findSimilarTasks(String searchLower) {
    if (searchLower.length < 2) return [];
    
    final List<TaskModel> similarTasks = [];
    
    for (final task in _tasks) {
      final titleLower = task.title.toLowerCase();
      final searchWords = searchLower.split(' ');
      bool isSimilar = false;
      
      for (final word in searchWords) {
        if (word.length >= 2 && titleLower.contains(word)) {
          isSimilar = true;
          break;
        }
      }
      if (!isSimilar && _isStringSimilar(searchLower, titleLower)) {
        isSimilar = true;
      }
      
      if (isSimilar) {
        similarTasks.add(task);
      }
    }
    
    return similarTasks.take(5).toList();
  }

  // Check if two strings are similar (basic fuzzy matching)
  bool _isStringSimilar(String str1, String str2) {
    if (str1.length > str2.length) {
      return str2.contains(str1.substring(0, str2.length.clamp(0, str1.length)));
    } else {
      return str1.contains(str2.substring(0, str1.length.clamp(0, str2.length)));
    }
  }

  Future<void> _loadTasks() async {
    try {
      _tasks = _hiveService.getTasks();
      notifyListeners();
    } catch (e) {
      // Handle loading errors silently
    }
  }

  Future<void> refreshTasks() async {
    try {
      await _loadTasks();
    } catch (e) {
      // Handle refresh errors silently
    }
  }

  void updateSearchQuery(String query) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      _searchQuery = query;
      notifyListeners();
    });
  }

  Future<void> addTask(TaskModel task) async {
    if (_isLoading) return;

    try {
      _isLoading = true;
      notifyListeners();

      await Future.delayed(const Duration(seconds: 2));
      await _hiveService.addTask(task);
      await _loadTasks();

    } catch (e) {
      // Handle add task errors silently
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Update task by ID (more reliable than index-based update)
  Future<void> updateTaskById(String taskId, TaskModel updatedTask) async {
    if (_isLoading) return;

    try {
      // Set loading state
      _isLoading = true;
      notifyListeners();
      await Future.delayed(const Duration(seconds: 2));
      final taskIndex = _tasks.indexWhere((task) => task.id == taskId);
      
      if (taskIndex != -1) {
        final success = await _hiveService.updateTask(taskIndex, updatedTask);
        
        if (success) {
          await _loadTasks();
        }
      }

    } catch (e) {
      // Handle update errors silently
    } finally {
      // Always turn off loading state
      _isLoading = false;
      notifyListeners();
    }
  }

  // Delete a task
  Future<void> deleteTask(int index) async {
    try {
      final success = await _hiveService.deleteTask(index);
      
      if (success) {
        await _loadTasks();
      } else {
        // Handle invalid index silently
      }
    } catch (e) {
      // Handle delete errors silently
    }
  }

  // Update search query and notify listeners
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  // Update status filter and notify listeners
  void setStatusFilter(TaskStatus? status) {
    _selectedFilter = status;
    notifyListeners();
  }

  // Get available blocking tasks for a specific task
  List<TaskModel> getAvailableBlockingTasks(String currentTaskId) {
    return _tasks.where((task) {
      // Can't block itself
      if (task.id == currentTaskId) {
        return false;
      }
      
      return true;
    }).toList();
  }

  // Check if there are any blocked tasks
  bool get hasBlockedTasks {
    return _tasks.any((task) => 
        task.blockedByTaskId != null && 
        task.blockedByTaskId!.isNotEmpty);
  }

  // Unblock all tasks - remove all blockedByTaskId references
  Future<void> unblockAllTasks() async {
    try {
      _isLoading = true;
      notifyListeners();

      // Clear all blocking relationships
      for (final task in _tasks) {
        if (task.blockedByTaskId != null && task.blockedByTaskId!.isNotEmpty) {
          task.blockedByTaskId = null;
          await task.save();
        }
      }

      await _loadTasks();
    } catch (e) {
      // Handle errors silently
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    // Cancel debounce timer when disposing
    _debounce?.cancel();
    super.dispose();
  }
}
