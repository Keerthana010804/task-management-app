import 'package:flutter/material.dart';
import 'package:task_manager_app/utils/constants.dart';
import '../models/task_model.dart';
import '../utils/app_theme.dart';

class TaskCardWidget extends StatefulWidget {
  final TaskModel task;
  final bool isBlocked;
  final String? searchQuery;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onTap;

  const TaskCardWidget({
    super.key,
    required this.task,
    required this.isBlocked,
    this.searchQuery,
    this.onEdit,
    this.onDelete,
    this.onTap,
  });

  @override
  State<TaskCardWidget> createState() => _TaskCardWidgetState();
}

class _TaskCardWidgetState extends State<TaskCardWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
    
    _opacityAnimation = Tween<double>(
      begin: 1.0,
      end: 0.8,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails details) {
    _animationController.forward();
  }

  void _handleTapUp(TapUpDetails details) {
    _animationController.reverse();
    if (!widget.isBlocked) {
      widget.onTap?.call();
    }
  }

  void _handleTapCancel() {
    _animationController.reverse();
  }

  // Get status color based on task status
  Color _getStatusColor(TaskStatus status) {
    switch (status) {
      case TaskStatus.todo:
        return AppTheme.todoColor;
      case TaskStatus.inProgress:
        return AppTheme.inProgressColor;
      case TaskStatus.done:
        return AppTheme.doneColor;
    }
  }

  // Format date for display
  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final taskDate = DateTime(date.year, date.month, date.day);
    
    final difference = taskDate.difference(today).inDays;
    
    if (difference == 0) {
      return 'Today';
    } else if (difference == 1) {
      return 'Tomorrow';
    } else if (difference == -1) {
      return 'Yesterday';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  // Build highlighted title with RichText
  Widget _buildHighlightedTitle() {
    if (widget.searchQuery == null || widget.searchQuery!.isEmpty) {
      return Text(
        widget.task.title,
        style: AppTheme.headline4,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      );
    }

    final String title = widget.task.title;
    final String query = widget.searchQuery!.toLowerCase();
    final String lowerTitle = title.toLowerCase();
    
    final List<TextSpan> spans = [];
    int lastMatchEnd = 0;
    for (int i = 0; i <= lowerTitle.length - query.length; i++) {
      final int matchStart = lowerTitle.indexOf(query, i);
      
      if (matchStart == -1) break;
      if (matchStart > lastMatchEnd) {
        spans.add(TextSpan(
          text: title.substring(lastMatchEnd, matchStart),
          style: AppTheme.headline4,
        ));
      }
      spans.add(TextSpan(
        text: title.substring(matchStart, matchStart + query.length),
        style: AppTheme.headline4.copyWith(
          color: AppTheme.primaryColor,
          backgroundColor: AppTheme.primaryLight,
        ),
      ));
      
      lastMatchEnd = matchStart + query.length;
      i = matchStart + query.length - 1;
    }
    if (lastMatchEnd < title.length) {
      spans.add(TextSpan(
        text: title.substring(lastMatchEnd),
        style: AppTheme.headline4,
      ));
    }
    
    return RichText(
      text: TextSpan(children: spans),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(
            horizontal: AppTheme.spacing16,
            vertical: AppTheme.spacing8,
          ),
          decoration: BoxDecoration(
            color: AppTheme.cardColor,
            borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
            boxShadow: [
              BoxShadow(
                color: AppTheme.shadowColor,
                blurRadius: 8,
                offset: const Offset(0, 2),
                spreadRadius: 1,
              ),
            ],
            border: widget.isBlocked
                ? Border.all(color: AppTheme.borderColor, width: 1)
                : null,
          ),
          child: Opacity(
            opacity: widget.isBlocked ? 0.6 : 1.0,
            child: Transform.scale(
              scale: _scaleAnimation.value,
              child: GestureDetector(
                onTapDown: widget.isBlocked ? null : _handleTapDown,
                onTapUp: widget.isBlocked ? null : _handleTapUp,
                onTapCancel: widget.isBlocked ? null : _handleTapCancel,
                child: Container(
                  padding: const EdgeInsets.all(AppTheme.spacing16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header with status and actions
                      Row(
                        children: [
                          // Status chip
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppTheme.spacing12,
                              vertical: AppTheme.spacing4,
                            ),
                            decoration: BoxDecoration(
                              color: _getStatusColor(widget.task.status),
                              borderRadius: BorderRadius.circular(
                                AppTheme.radiusSmall,
                              ),
                            ),
                            child: Text(
                              widget.task.status.displayText,
                              style: AppTheme.caption.copyWith(
                                color: AppTheme.surfaceColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          
                          const Spacer(),
                          
                          // Action buttons
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Edit button
                              if (widget.onEdit != null)
                                IconButton(
                                  onPressed: widget.isBlocked ? null : widget.onEdit,
                                  icon: const Icon(Icons.edit_outlined),
                                  iconSize: 20,
                                  color: widget.isBlocked
                                      ? AppTheme.textHint
                                      : AppTheme.textSecondary,
                                  splashRadius: 24,
                                ),
                              
                              // Delete button
                              if (widget.onDelete != null)
                                IconButton(
                                  onPressed: widget.isBlocked ? null : widget.onDelete,
                                  icon: const Icon(Icons.delete_outline),
                                  iconSize: 20,
                                  color: widget.isBlocked
                                      ? AppTheme.textHint
                                      : AppTheme.errorColor,
                                  splashRadius: 24,
                                ),
                            ],
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: AppTheme.spacing12),
                      
                      // Task title with highlighting
                      _buildHighlightedTitle(),
                      
                      const SizedBox(height: AppTheme.spacing8),
                      
                      // Task description
                      if (widget.task.description.isNotEmpty) ...[
                        Text(
                          widget.task.description,
                          style: AppTheme.bodyText2,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: AppTheme.spacing8),
                      ],
                      
                      // Footer with due date and blocked info
                      Row(
                        children: [
                          // Due date
                          Icon(
                            Icons.calendar_today_outlined,
                            size: 16,
                            color: AppTheme.textHint,
                          ),
                          const SizedBox(width: AppTheme.spacing4),
                          Text(
                            widget.task.hasDueDate 
                                ? _formatDate(widget.task.dueDate)
                                : 'No due date',
                            style: AppTheme.caption.copyWith(
                              color: widget.task.hasDueDate 
                                  ? AppTheme.textSecondary 
                                  : AppTheme.textHint,
                            ),
                          ),
                          
                          const Spacer(),
                          
                          // Blocked indicator
                          if (widget.isBlocked) ...[
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppTheme.spacing8,
                                vertical: AppTheme.spacing2,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.warningColor.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(
                                  AppTheme.radiusSmall,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.block,
                                    size: 14,
                                    color: AppTheme.warningColor,
                                  ),
                                  const SizedBox(width: AppTheme.spacing4),
                                  Text(
                                    AppConstants.blocked,
                                    style: AppTheme.caption.copyWith(
                                      color: AppTheme.warningColor,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
