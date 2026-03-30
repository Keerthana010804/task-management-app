import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:task_manager_app/utils/constants.dart';
import '../models/task_model.dart';
import '../viewmodels/task_viewmodel.dart';
import '../widgets/task_card_widget.dart';
import '../utils/app_theme.dart';

class TaskListView extends StatefulWidget {
  const TaskListView({super.key});

  @override
  State<TaskListView> createState() => _TaskListViewState();
}

class _TaskListViewState extends State<TaskListView>
    with SingleTickerProviderStateMixin {
  late AnimationController _fabAnimationController;
  late Animation<double> _fabScaleAnimation;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fabAnimationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _fabScaleAnimation = Tween<double>(begin: 1.0, end: 0.9).animate(
      CurvedAnimation(parent: _fabAnimationController, curve: Curves.easeInOut),
    );

    // Load tasks when screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TaskViewModel>().refreshTasks();
    });
  }

  @override
  void dispose() {
    _fabAnimationController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _handleFabPressDown() {
    _fabAnimationController.forward();
  }

  void _handleFabPressUp() {
    _fabAnimationController.reverse();
    _navigateToTaskForm();
  }

  void _handleFabPressCancel() {
    _fabAnimationController.reverse();
  }

  void _navigateToTaskForm([TaskModel? task]) async {
    await Navigator.pushNamed(context, '/task_form', arguments: task);
    // Refresh tasks when returning from form
    if (mounted) {
      context.read<TaskViewModel>().refreshTasks();
    }
  }

  // Unblock all tasks
  Future<void> _unblockAllTasks(TaskViewModel viewModel) async {
    try {
      await viewModel.unblockAllTasks();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('All tasks have been unblocked'),
            backgroundColor: AppTheme.successColor,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error unblocking tasks'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    }
  }

  // Build dashboard summary cards
  Widget _buildDashboardSummary(TaskViewModel viewModel) {
    final allTasks = viewModel.tasks;
    final todoCount = allTasks
        .where((task) => task.status == TaskStatus.todo)
        .length;
    final inProgressCount = allTasks
        .where((task) => task.status == TaskStatus.inProgress)
        .length;
    final completedCount = allTasks
        .where((task) => task.status == TaskStatus.done)
        .length;
    final blockedCount = allTasks
        .where((task) => _isTaskBlocked(task, allTasks))
        .length;

    return Container(
      margin: const EdgeInsets.all(AppTheme.spacing16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(
              left: AppTheme.spacing4,
              bottom: AppTheme.spacing16,
            ),
            child: Text(AppConstants.taskOverview, style: AppTheme.headline3),
          ),

          // Summary cards
          Row(
            children: [
              // Total Tasks
              Expanded(
                child: _buildSummaryCard(
                  AppConstants.total,
                  allTasks.length.toString(),
                  Icons.task_alt_outlined,
                  AppTheme.primaryColor,
                ),
              ),
              const SizedBox(width: AppTheme.spacing12),

              // To-Do Tasks
              Expanded(
                child: _buildSummaryCard(
                  AppConstants.toDo,
                  todoCount.toString(),
                  Icons.check_box_outline_blank,
                  AppTheme.todoColor,
                ),
              ),
              const SizedBox(width: AppTheme.spacing12),

              // In Progress
              Expanded(
                child: _buildSummaryCard(
                  AppConstants.inProgress,
                  inProgressCount.toString(),
                  Icons.pending_outlined,
                  AppTheme.inProgressColor,
                ),
              ),
              const SizedBox(width: AppTheme.spacing12),

              // Done
              Expanded(
                child: _buildSummaryCard(
                  AppConstants.done,
                  completedCount.toString(),
                  Icons.check_circle_outline,
                  AppTheme.doneColor,
                ),
              ),
              const SizedBox(width: AppTheme.spacing12),

              // Blocked
              Expanded(
                child: _buildSummaryCard(
                  AppConstants.blocked,
                  blockedCount.toString(),
                  Icons.block_outlined,
                  AppTheme.errorColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Build individual summary card
  Widget _buildSummaryCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacing12),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        border: Border.all(color: AppTheme.borderColor),
        boxShadow: [
          BoxShadow(
            color: AppTheme.shadowColor,
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon
          Container(
            padding: const EdgeInsets.all(AppTheme.spacing8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
            ),
            child: Icon(icon, size: 20, color: color),
          ),

          const SizedBox(height: AppTheme.spacing8),

          // Value
          Text(
            value,
            style: AppTheme.headline2.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: AppTheme.spacing2),

          // Title
          Text(
            title,
            style: AppTheme.caption.copyWith(color: AppTheme.textSecondary),
          ),
        ],
      ),
    );
  }

  // Build modern search and filter section
  Widget _buildSearchAndFilter(TaskViewModel viewModel) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppTheme.spacing16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Search bar
          Container(
            decoration: BoxDecoration(
              color: AppTheme.surfaceColor,
              borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
              border: Border.all(color: AppTheme.borderColor),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.shadowColor,
                  blurRadius: 4,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: AppConstants.searchTaskHint,
                prefixIcon: const Icon(Icons.search_outlined),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          viewModel.setSearchQuery('');
                        },
                      )
                    : null,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.spacing16,
                  vertical: AppTheme.spacing12,
                ),
              ),
              onChanged: (value) {
                viewModel.updateSearchQuery(value);
                setState(() {});
              },
            ),
          ),

          const SizedBox(height: AppTheme.spacing16),

          // Filter chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildFilterChip(
                  AppConstants.all,
                  viewModel.statusFilter == null,
                  () => viewModel.setStatusFilter(null),
                ),
                const SizedBox(width: AppTheme.spacing8),
                _buildFilterChip(
                  AppConstants.toDo,
                  viewModel.statusFilter == TaskStatus.todo,
                  () => viewModel.setStatusFilter(TaskStatus.todo),
                  AppTheme.todoColor,
                ),
                const SizedBox(width: AppTheme.spacing8),
                _buildFilterChip(
                  AppConstants.inProgress,
                  viewModel.statusFilter == TaskStatus.inProgress,
                  () => viewModel.setStatusFilter(TaskStatus.inProgress),
                  AppTheme.inProgressColor,
                ),
                const SizedBox(width: AppTheme.spacing8),
                _buildFilterChip(
                  AppConstants.done,
                  viewModel.statusFilter == TaskStatus.done,
                  () => viewModel.setStatusFilter(TaskStatus.done),
                  AppTheme.doneColor,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Build filter chip
  Widget _buildFilterChip(
    String label,
    bool isSelected,
    VoidCallback onTap, [
    Color? color,
  ]) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (_) => onTap(),
        backgroundColor: AppTheme.surfaceColor,
        selectedColor: color?.withOpacity(0.2) ?? AppTheme.primaryLight,
        checkmarkColor: color ?? AppTheme.primaryColor,
        labelStyle: TextStyle(
          color: isSelected
              ? (color ?? AppTheme.primaryColor)
              : AppTheme.textSecondary,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
        ),
        side: BorderSide(
          color: isSelected
              ? (color ?? AppTheme.primaryColor)
              : AppTheme.borderColor,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        ),
      ),
    );
  }

  // Check if task is blocked by another task
  bool _isTaskBlocked(TaskModel task, List<TaskModel> allTasks) {
    if (task.blockedByTaskId == null || task.blockedByTaskId!.isEmpty) {
      return false;
    }

    final blockingTask = allTasks
        .where((t) => t.id == task.blockedByTaskId)
        .firstOrNull;

    return blockingTask != null && blockingTask.status != TaskStatus.done;
  }

  // Build empty state
  Widget _buildEmptyState() {
    return Consumer<TaskViewModel>(
      builder: (context, viewModel, child) {
        final searchQuery = viewModel.searchQuery;
        final hasSearch = searchQuery.isNotEmpty;

        return Center(
          child: Padding(
            padding: const EdgeInsets.all(AppTheme.spacing32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(AppTheme.spacing24),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryLight,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.task_alt_outlined,
                    size: 64,
                    color: AppTheme.primaryColor,
                  ),
                ),

                const SizedBox(height: AppTheme.spacing24),

                Text(
                  hasSearch ? 'No exact matches found' : 'No tasks yet',
                  style: AppTheme.headline3,
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: AppTheme.spacing8),

                Text(
                  hasSearch
                      ? 'Try searching for something else'
                      : 'Tap + to create your first task',
                  style: AppTheme.bodyText2,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text(
          AppConstants.appName,
          style: AppTheme.headline3.copyWith(color: AppTheme.surfaceColor),
        ),
        backgroundColor: AppTheme.primaryColor,
        elevation: AppTheme.elevationSmall,
        centerTitle: true,
      ),
      body: Consumer<TaskViewModel>(
        builder: (context, viewModel, child) {
          return RefreshIndicator(
            onRefresh: () async {
              await viewModel.refreshTasks();
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildDashboardSummary(viewModel),
                  _buildSearchAndFilter(viewModel),
                  const SizedBox(height: AppTheme.spacing16),

                  // Unblock All Tasks button (only show when there are blocked tasks)
                  Consumer<TaskViewModel>(
                    builder: (context, viewModel, child) {
                      if (viewModel.hasBlockedTasks) {
                        return Container(
                          margin: const EdgeInsets.symmetric(horizontal: AppTheme.spacing16, vertical: AppTheme.spacing8),
                          child: ElevatedButton.icon(
                            onPressed: viewModel.isLoading ? null : () => _unblockAllTasks(viewModel),
                            icon: const Icon(Icons.lock_open),
                            label: const Text('Unblock All Tasks'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.warningColor,
                              foregroundColor: AppTheme.surfaceColor,
                              padding: const EdgeInsets.symmetric(vertical: 12, horizontal:8),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                              ),
                            ),
                          ),
                        );
                      }
                      return const SizedBox.shrink();
                    },
                  ),

                  const SizedBox(height: AppTheme.spacing16),

                  // Task list or empty state
                  if (viewModel.filteredTasks.isEmpty) ...[
                    _buildEmptyState(),
                  ] else ...[
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: ListView.builder(
                        key: ValueKey(viewModel.filteredTasks.length),
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        padding: const EdgeInsets.only(
                          bottom: AppTheme.spacing100,
                        ),
                        itemCount: viewModel.filteredTasks.length,
                        itemBuilder: (context, index) {
                          final task = viewModel.filteredTasks[index];
                          final isBlocked = _isTaskBlocked(
                            task,
                            viewModel.tasks,
                          );

                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            curve: Curves.easeInOut,
                            child: TaskCardWidget(
                              key: ValueKey(task.id),
                              task: task,
                              isBlocked: isBlocked,
                              searchQuery: viewModel.searchQuery,
                              onEdit: isBlocked ? null : () => _navigateToTaskForm(task),
                              onDelete: () =>
                                  _showDeleteDialog(viewModel, task),
                              onTap: isBlocked ? null : () => _navigateToTaskForm(task),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
      // Modern Floating Action Button
      floatingActionButton: AnimatedBuilder(
        animation: _fabAnimationController,
        builder: (context, child) {
          return Transform.scale(
            scale: _fabScaleAnimation.value,
            child: GestureDetector(
              onTapDown: (_) => _handleFabPressDown(),
              onTapUp: (_) => _handleFabPressUp(),
              onTapCancel: () => _handleFabPressCancel(),
              child: FloatingActionButton.extended(
                onPressed: _navigateToTaskForm,
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: AppTheme.surfaceColor,
                elevation: AppTheme.elevationMedium,
                tooltip: AppConstants.addTask,
                icon: const Icon(Icons.add),
                label: const Text(AppConstants.addTask),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
                ),
              ),
            ),
          );
        },
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  // Show delete confirmation dialog
  void _showDeleteDialog(TaskViewModel viewModel, TaskModel task) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(AppConstants.deleteTask, style: AppTheme.headline4),
          content: Text(
            'Are you sure you want to delete "${task.title}"? This action cannot be undone.',
            style: AppTheme.bodyText1,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                AppConstants.cancel,
                style: AppTheme.button.copyWith(color: AppTheme.textSecondary),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                // Find task index and delete
                final index = viewModel.tasks.indexWhere(
                  (t) => t.id == task.id,
                );
                if (index != -1) {
                  viewModel.deleteTask(index);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.errorColor,
                foregroundColor: AppTheme.surfaceColor,
              ),
              child: const Text(AppConstants.delete),
            ),
          ],
        );
      },
    );
  }
}
