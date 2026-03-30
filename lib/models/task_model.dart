import 'package:hive/hive.dart';
part 'task_model.g.dart';

// Extension to provide status text for TaskStatus enum
extension TaskStatusExtension on TaskStatus {
  String get displayText {
    switch (this) {
      case TaskStatus.todo:
        return 'To-Do';
      case TaskStatus.inProgress:
        return 'In Progress';
      case TaskStatus.done:
        return 'Done';
    }
  }
}

// Enum for task status with Hive type ID 0
@HiveType(typeId: 0)
enum TaskStatus {
  @HiveField(0)
  todo,
  @HiveField(1)
  inProgress,
  @HiveField(2)
  done,
}

// Task model with Hive annotations
// TypeId: 1 (must be unique across all Hive models)
@HiveType(typeId: 1)
class TaskModel extends HiveObject {
  @HiveField(0)
  String id;
  
  @HiveField(1)
  String title;
  
  @HiveField(2)
  String description;
  
  @HiveField(3)
  DateTime dueDate;
  
  @HiveField(4)
  TaskStatus status;
  
  @HiveField(5)
  String? blockedByTaskId;
  
  @HiveField(6)
  bool hasDueDate;

  TaskModel({
    required this.id,
    required this.title,
    required this.description,
    required this.dueDate,
    this.status = TaskStatus.todo,
    this.blockedByTaskId,
    this.hasDueDate = false,
  });

  // Helper method to get status as readable string
  String get statusText {
    switch (status) {
      case TaskStatus.todo:
        return 'To-Do';
      case TaskStatus.inProgress:
        return 'In Progress';
      case TaskStatus.done:
        return 'Done';
    }
  }

  // Helper method to check if task is blocked
  bool get isBlocked => blockedByTaskId != null && blockedByTaskId!.isNotEmpty;
}
