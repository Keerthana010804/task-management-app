import 'package:shared_preferences/shared_preferences.dart';
import '../models/task_model.dart';

// Draft Service: Handles persistent storage of task form drafts
// Ensures user data survives app restarts and navigation
class DraftService {
  static const String _draftTitleKey = 'draft_title';
  static const String _draftDescriptionKey = 'draft_description';
  static const String _draftDueDateKey = 'draft_due_date';
  static const String _draftStatusKey = 'draft_status';
  static const String _draftBlockedByKey = 'draft_blocked_by';
  static const String _draftEditingTaskIdKey = 'draft_editing_task_id';

  // Save draft data to SharedPreferences
  static Future<void> saveDraft({
    String? title,
    String? description,
    String? dueDate,
    String? status,
    String? blockedBy,
    String? editingTaskId,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Only save if not editing existing task (to avoid overwriting)
      if (editingTaskId == null) {
        if (title != null && title.isNotEmpty) {
          await prefs.setString(_draftTitleKey, title);
        } else {
          await prefs.remove(_draftTitleKey);
        }
        
        if (description != null && description.isNotEmpty) {
          await prefs.setString(_draftDescriptionKey, description);
        } else {
          await prefs.remove(_draftDescriptionKey);
        }
        
        if (dueDate != null && dueDate.isNotEmpty) {
          await prefs.setString(_draftDueDateKey, dueDate);
        } else {
          await prefs.remove(_draftDueDateKey);
        }
        
        if (status != null && status.isNotEmpty) {
          await prefs.setString(_draftStatusKey, status);
        } else {
          await prefs.remove(_draftStatusKey);
        }
        
        if (blockedBy != null && blockedBy.isNotEmpty) {
          await prefs.setString(_draftBlockedByKey, blockedBy);
        } else {
          await prefs.remove(_draftBlockedByKey);
        }
      }
      
      // Store editing task ID separately
      if (editingTaskId != null) {
        await prefs.remove(_draftEditingTaskIdKey);
      } else {
        await prefs.remove(_draftEditingTaskIdKey);
      }
      
    } catch (e) {
      // Handle draft saving errors silently
    }
  }

  // Load draft data from SharedPreferences
  static Future<Map<String, String?>> loadDraft() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      return {
        'title': prefs.getString(_draftTitleKey),
        'description': prefs.getString(_draftDescriptionKey),
        'dueDate': prefs.getString(_draftDueDateKey),
        'status': prefs.getString(_draftStatusKey),
        'blockedBy': prefs.getString(_draftBlockedByKey),
        'editingTaskId': prefs.getString(_draftEditingTaskIdKey),
      };
    } catch (e) {
      // Handle draft loading errors silently
      return {};
    }
  }

  // Clear all draft data
  static Future<void> clearDraft() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      await prefs.remove(_draftTitleKey);
      await prefs.remove(_draftDescriptionKey);
      await prefs.remove(_draftDueDateKey);
      await prefs.remove(_draftStatusKey);
      await prefs.remove(_draftBlockedByKey);
      await prefs.remove(_draftEditingTaskIdKey);
      
    } catch (e) {
      // Handle draft clearing errors silently
    }
  }

  // Check if draft exists
  static Future<bool> hasDraft() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final title = prefs.getString(_draftTitleKey);
      return title != null && title.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  // Get editing task ID from draft
  static Future<String?> getEditingTaskId() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_draftEditingTaskIdKey);
    } catch (e) {
      return null;
    }
  }

  // Parse task status from string
  static TaskStatus? parseStatus(String? statusString) {
    if (statusString == null) return null;
    
    switch (statusString.toLowerCase()) {
      case 'todo':
        return TaskStatus.todo;
      case 'inprogress':
        return TaskStatus.inProgress;
      case 'done':
        return TaskStatus.done;
      default:
        return null;
    }
  }

  // Convert task status to string
  static String? statusToString(TaskStatus? status) {
    if (status == null) return null;
    
    switch (status) {
      case TaskStatus.todo:
        return 'todo';
      case TaskStatus.inProgress:
        return 'inprogress';
      case TaskStatus.done:
        return 'done';
    }
  }
}
