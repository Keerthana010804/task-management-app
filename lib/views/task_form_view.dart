import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/task_model.dart';
import '../viewmodels/task_viewmodel.dart';
import '../services/draft_service.dart';
import '../utils/app_theme.dart';
class TaskFormView extends StatefulWidget {
  const TaskFormView({super.key});

  @override
  State<TaskFormView> createState() => _TaskFormViewState();
}

class _TaskFormViewState extends State<TaskFormView> {
  // Form controllers
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  
  // Form state
  DateTime? _selectedDueDate;
  TaskStatus _selectedStatus = TaskStatus.todo;
  String? _selectedBlockingTaskId;
  
  // Form key
  final _formKey = GlobalKey<FormState>();
  
  // Mode and state
  bool _isEditMode = false;
  TaskModel? _editingTask;
  bool _isLoadingDraft = false;
  Map<String, dynamic>? _draftData;
  
  // Available tasks
  List<TaskModel> _availableTasks = [];
  
  // Initialization flag
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _descriptionController = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInitialized) {
      _isInitialized = true;
      _determineModeAndLoadTasks();
    }
  }

  // Determine mode and load tasks, then handle form initialization
  void _determineModeAndLoadTasks() {
    final task = ModalRoute.of(context)?.settings.arguments as TaskModel?;
    
    if (task != null) {
      // EDIT MODE
      setState(() {
        _isEditMode = true;
        _editingTask = task;
        _titleController.text = task.title;
        _descriptionController.text = task.description;
        
        if (task.hasDueDate) {
          _selectedDueDate = task.dueDate;
        } else {
          _selectedDueDate = null;
        }
        
        _selectedStatus = task.status;
        _selectedBlockingTaskId = task.blockedByTaskId;
      });
    } else {
      // CREATE MODE
      setState(() {
        _isEditMode = false;
        _editingTask = null;
        _selectedStatus = TaskStatus.todo;
        _selectedBlockingTaskId = null;
        _selectedDueDate = null;
      });
      
      _loadDraft();
    }
    
    _loadAvailableTasks();
  }

  Future<void> _loadDraft() async {
    if (_isEditMode) return;
    
    setState(() => _isLoadingDraft = true);

    try {
      final draft = await DraftService.loadDraft();
      final editingTaskId = await DraftService.getEditingTaskId();
      
      setState(() {
        _draftData = draft;
        
        if (editingTaskId == null) {
          _titleController.text = draft['title'] ?? '';
          _descriptionController.text = draft['description'] ?? '';
          _selectedDueDate = draft['dueDate'] != null 
              ? DateTime.tryParse(draft['dueDate']!) 
              : null;
          _selectedStatus = DraftService.parseStatus(draft['status']) ?? TaskStatus.todo;
          _selectedBlockingTaskId = draft['blockedBy'];
        }
        
        _isLoadingDraft = false;
      });
    } catch (e) {
      setState(() => _isLoadingDraft = false);
    }
  }

  void _autoSaveDraft() {
    if (!_isEditMode) {
      DraftService.saveDraft(
        title: _titleController.text.trim().isEmpty ? null : _titleController.text.trim(),
        description: _descriptionController.text.trim().isEmpty ? null : _descriptionController.text.trim(),
        dueDate: _selectedDueDate?.toIso8601String(),
        status: DraftService.statusToString(_selectedStatus),
        blockedBy: _selectedBlockingTaskId?.isEmpty == true ? null : _selectedBlockingTaskId,
      );
    }
  }

  // Load available tasks for blocking dropdown (with current task exclusion)
  void _loadAvailableTasks() {
    final viewModel = context.read<TaskViewModel>();

    setState(() {
      if (_isEditMode && _editingTask != null) {
        _availableTasks = viewModel.tasks
            .where((task) => task.id != _editingTask!.id)
            .toList();
      } else {
        _availableTasks = viewModel.tasks;
      }

      if (_selectedBlockingTaskId != null) {
        final exists = _availableTasks
            .any((task) => task.id == _selectedBlockingTaskId);
        if (!exists) {
          _selectedBlockingTaskId = null;
        }
      }
    });
  }

  @override
  void dispose() {
    // Cancel any pending operations
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditMode ? 'Edit Task' : 'Create Task'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: AppTheme.surfaceColor,
        elevation: 0,
        actions: [
          if (!_isEditMode)
            IconButton(
              icon: const Icon(Icons.clear),
              onPressed: () async {
                await DraftService.clearDraft();
                if (context.mounted) {
                  Navigator.of(context).pop();
                }
              },
              tooltip: 'Clear draft and cancel',
            ),
        ],
      ),
      body: _isLoadingDraft
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Loading draft...'),
                ],
              ),
            )
          : Consumer<TaskViewModel>(
              builder: (context, viewModel, child) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 16),
                        
                        // Edit Mode Indicator
                        if (_isEditMode) ...[
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            margin: const EdgeInsets.only(bottom: 16),
                            decoration: BoxDecoration(
                              color: Colors.blue[50],
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.blue[200]!),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.edit, color: Colors.blue[600], size: 20),
                                const SizedBox(width: 8),
                                Text(
                                  'Editing existing task',
                                  style: TextStyle(
                                    color: Colors.blue[600],
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        
                        // Title Field (Required)
                        _buildTitleField(),
                        const SizedBox(height: 16),
                        
                        // Description Field (Optional)
                        _buildDescriptionField(),
                        const SizedBox(height: 16),
                        
                        // Due Date Field
                        _buildDueDateField(),
                        const SizedBox(height: 16),
                        
                        // Status Dropdown
                        _buildStatusDropdown(),
                        const SizedBox(height: 16),
                        
                        // Blocked By Dropdown
                        _buildBlockedByDropdown(),
                        const SizedBox(height: 32),
                        
                        // Save Button
                        _buildSaveButton(viewModel),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  // Title text field with validation and auto-save
  Widget _buildTitleField() {
    return TextFormField(
      controller: _titleController,
      onChanged: (value) {
        // Auto-save draft on text change
        _autoSaveDraft();
      },
      decoration: InputDecoration(
        labelText: 'Title *',
        hintText: 'Enter task title',
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.blue[600]!),
        ),
        filled: true,
        fillColor: Colors.grey[50],
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Title is required';
        }
        return null;
      },
    );
  }

  // Description text field (multiline) with auto-save
  Widget _buildDescriptionField() {
    return TextFormField(
      controller: _descriptionController,
      onChanged: (value) {
        // Auto-save draft on text change
        _autoSaveDraft();
      },
      decoration: InputDecoration(
        labelText: 'Description',
        hintText: 'Enter task description (optional)',
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.blue[600]!),
        ),
        filled: true,
        fillColor: Colors.grey[50],
      ),
      maxLines: 3,
      minLines: 2,
    );
  }

  // Due date picker field
  Widget _buildDueDateField() {
    return InkWell(
      onTap: _selectDueDate,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[300]!),
          borderRadius: BorderRadius.circular(12),
          color: Colors.grey[50],
        ),
        child: Row(
          children: [
            Icon(Icons.calendar_today, color: Colors.grey[600]),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                _selectedDueDate != null
                    ? _formatDate(_selectedDueDate!)
                    : 'No due date',
                style: TextStyle(
                  color: _selectedDueDate != null ? Colors.black87 : Colors.grey[500],
                  fontSize: 16,
                ),
              ),
            ),
            if (_selectedDueDate != null) ...[
              // Clear button for selected date
              IconButton(
                icon: const Icon(Icons.clear, size: 18),
                onPressed: () {
                  setState(() {
                    _selectedDueDate = null;
                  });
                  _autoSaveDraft();
                },
                color: Colors.grey[600],
                tooltip: 'Clear due date',
              ),
            ] else ...[
              Icon(Icons.arrow_drop_down, color: Colors.grey),
            ],
          ],
        ),
      ),
    );
  }

  // Status dropdown
  Widget _buildStatusDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Status',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Colors.grey[700],
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey[300]!),
            borderRadius: BorderRadius.circular(12),
            color: Colors.grey[50],
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<TaskStatus>(
              value: _selectedStatus,
              isExpanded: true,
              items: TaskStatus.values.map((status) {
                return DropdownMenuItem<TaskStatus>(
                  value: status,
                  child: Text(status.displayText),
                );
              }).toList(),
              onChanged: (TaskStatus? value) {
                if (value != null) {
                  setState(() {
                    _selectedStatus = value;
                  });
                }
              },
            ),
          ),
        ),
      ],
    );
  }

  // Blocked By dropdown with cycle detection
  Widget _buildBlockedByDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Blocked By',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Colors.grey[700],
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            border: Border.all(
              color: Colors.grey[300]!,
            ),
            borderRadius: BorderRadius.circular(12),
            color: Colors.grey[50],
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: (_selectedBlockingTaskId?.isEmpty == true) ? null : _selectedBlockingTaskId,
              hint: Text(
                _availableTasks.isEmpty 
                    ? 'No tasks available' 
                    : 'Select blocking task (optional)',
                style: TextStyle(
                  color: _availableTasks.isEmpty 
                      ? Colors.grey[500] 
                      : Colors.black54,
                ),
              ),
              isExpanded: true,
              items: [
                // None option
                const DropdownMenuItem<String>(
                  value: '',
                  child: Text('None'),
                ),
                if (_availableTasks.isNotEmpty)
                  ..._availableTasks.map(
                    (task) => DropdownMenuItem<String>(
                      value: task.id,
                      child: Text(task.title),
                    ),
                  ),
              ],
              onChanged: (value) {
                setState(() {
                  _selectedBlockingTaskId = value?.isEmpty == true ? null : value;
                });
                _autoSaveDraft();
              },
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Note: Select another task that must be completed before this one.',
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
            fontStyle: FontStyle.italic,
          ),
        ),
      ],
    );
  }

  // Save button with loading state
  Widget _buildSaveButton(TaskViewModel viewModel) {
    return ElevatedButton(
      onPressed: viewModel.isLoading ? null : _saveTask,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: AppTheme.surfaceColor,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        ),
        elevation: AppTheme.elevationSmall,
      ),
      child: viewModel.isLoading
          ? const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ),
                SizedBox(width: 12),
                Text('Saving...'),
              ],
            )
          : Text(_isEditMode ? 'Update Task' : 'Create Task'),
    );
  }

  // Show date picker
  Future<void> _selectDueDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDueDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    
    if (picked != null) {
      setState(() {
        _selectedDueDate = picked;
      });
    }
  }
  Future<void> _saveTask() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final viewModel = context.read<TaskViewModel>();

    final task = TaskModel(
      id: _editingTask?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      dueDate: _selectedDueDate ?? DateTime.now(),
      hasDueDate: _selectedDueDate != null,
      status: _selectedStatus,
      blockedByTaskId: _selectedBlockingTaskId?.isEmpty == true ? null : _selectedBlockingTaskId,
    );

    try {
      if (_isEditMode) {
        await viewModel.updateTaskById(_editingTask!.id, task);
      } else {
        await viewModel.addTask(task);
      }
      if (!_isEditMode) {
        await DraftService.clearDraft();
      }
      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error saving task: $e'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 3),
        ),
      );
    }
  }

  // Format date for display
  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
