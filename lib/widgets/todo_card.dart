import 'package:flutter/material.dart';
import 'dart:async';
import '../models/todo_model.dart';
import '../utils/constants.dart';

class TodoCard extends StatefulWidget {
  final TodoModel todo;
  final VoidCallback onToggleComplete;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final Function(int) onTimeUpdate;

  const TodoCard({
    Key? key,
    required this.todo,
    required this.onToggleComplete,
    required this.onEdit,
    required this.onDelete,
    required this.onTimeUpdate,
  }) : super(key: key);

  @override
  State<TodoCard> createState() => _TodoCardState();
}

class _TodoCardState extends State<TodoCard> with SingleTickerProviderStateMixin {
  bool _isTimerRunning = false;
  Timer? _timer;
  int _sessionMinutes = 0;
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _timer?.cancel();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Dismissible(
            key: Key(widget.todo.id),
            direction: DismissDirection.endToStart,
            onDismissed: (_) => widget.onDelete(),
            background: _buildSwipeBackground(),
            child: Card(
              margin: const EdgeInsets.only(bottom: 12),
              elevation: widget.todo.isCompleted ? 2 : 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: _getPriorityGradient(),
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: widget.onToggleComplete,
                    onTapDown: (_) => _animationController.forward(),
                    onTapUp: (_) => _animationController.reverse(),
                    onTapCancel: () => _animationController.reverse(),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildHeader(),
                          if (widget.todo.description?.isNotEmpty ?? false) ...[
                            const SizedBox(height: 8),
                            _buildDescription(),
                          ],
                          const SizedBox(height: 12),
                          _buildFooter(),
                          if (_isTimerRunning) _buildTimerSection(),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSwipeBackground() {
    return Container(
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 20),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.dangerColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Icon(Icons.delete, color: Colors.white, size: 28),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        _buildCheckbox(),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            widget.todo.title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: widget.todo.isCompleted
                  ? (Theme.of(context).brightness == Brightness.dark
                  ? Colors.white60
                  : AppColors.textSecondary)
                  : (Theme.of(context).brightness == Brightness.dark
                  ? Colors.white
                  : AppColors.textPrimary),
              decoration: widget.todo.isCompleted
                  ? TextDecoration.lineThrough
                  : TextDecoration.none,
            ),
          ),
        ),
        _buildActionButtons(),
      ],
    );
  }


  Widget _buildCheckbox() {
    return GestureDetector(
      onTap: widget.onToggleComplete,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: widget.todo.isCompleted
                ? AppColors.successColor
                : widget.todo.priority.color,
            width: 2,
          ),
          color: widget.todo.isCompleted
              ? AppColors.successColor
              : Colors.transparent,
        ),
        child: widget.todo.isCompleted
            ? const Icon(Icons.check, color: Colors.white, size: 16)
            : null,
      ),
    );
  }

  Widget _buildDescription() {
    return Text(
      widget.todo.description!,
      style: TextStyle(
        fontSize: 14,
        color: widget.todo.isCompleted
            ? AppColors.textSecondary.withValues(alpha: 0.7)
            : AppColors.textSecondary,
        decoration: widget.todo.isCompleted
            ? TextDecoration.lineThrough
            : TextDecoration.none,
      ),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildFooter() {
    return Row(
      children: [
        _buildPriorityBadge(),
        if (widget.todo.category != null) ...[
          const SizedBox(width: 8),
          _buildCategoryBadge(),
        ],
        if (widget.todo.dueDate != null) ...[
          const SizedBox(width: 8),
          _buildDueDateBadge(),
        ],
        const Spacer(),
        if (widget.todo.timeSpent > 0 || _isTimerRunning) _buildTimeInfo(),
      ],
    );
  }

  Widget _buildPriorityBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: widget.todo.priority.color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: widget.todo.priority.color.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Text(
        widget.todo.priority.displayName,
        style: TextStyle(
          fontSize: 12,
          color: Theme.of(context).brightness == Brightness.dark
              ? Colors.white
              : widget.todo.priority.color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildCategoryBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.primaryColor.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        widget.todo.category!,
        style: TextStyle(
          fontSize: 12,
          color: Theme.of(context).brightness == Brightness.dark
              ? Colors.white
              : AppColors.primaryColor,
          fontWeight: FontWeight.w600,
        ),
      ),

    );
  }

  Widget _buildDueDateBadge() {
    final isOverdue = widget.todo.dueDate!.isBefore(DateTime.now()) &&
        !widget.todo.isCompleted;
    final isToday = _isSameDay(widget.todo.dueDate!, DateTime.now());

    Color badgeColor = AppColors.textSecondary;
    if (isOverdue) {
      badgeColor = AppColors.dangerColor;
    } else if (isToday) {
      badgeColor = AppColors.warningColor;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: badgeColor.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.schedule,
            size: 12,
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.white
                : badgeColor,
          ),

          const SizedBox(width: 4),
          Text(
            _formatDueDate(widget.todo.dueDate!, widget.todo.dueTime),
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.white
                  : badgeColor,
              fontWeight: FontWeight.w600,
            ),
          ),

        ],
      ),
    );
  }

  Widget _buildTimeInfo() {
    final totalMinutes = widget.todo.timeSpent + _sessionMinutes;
    final timeColor = _isTimerRunning
        ? AppColors.successColor
        : AppColors.textSecondary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: timeColor.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _isTimerRunning ? Icons.timer : Icons.access_time,
            size: 12,
            color: timeColor,
          ),
          const SizedBox(width: 4),
          Text(
            _formatTime(totalMinutes),
            style: TextStyle(
              fontSize: 12,
              color: timeColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          onPressed: _toggleTimer,
          icon: Icon(_isTimerRunning ? Icons.pause : Icons.play_arrow),
          color: _isTimerRunning ? AppColors.dangerColor : AppColors.successColor,
          iconSize: 20,
        ),
        IconButton(
          onPressed: widget.onEdit,
          icon: const Icon(Icons.edit_outlined),
          color: AppColors.primaryColor,
          iconSize: 20,
        ),
      ],
    );
  }

  Widget _buildTimerSection() {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.successColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: AppColors.successColor.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: AppColors.successColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            'Timer running: ${_formatTime(_sessionMinutes)}',
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.successColor,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          TextButton(
            onPressed: _stopAndSaveTimer,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.successColor,
              minimumSize: Size.zero,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            ),
            child: const Text('Stop'),
          ),
        ],
      ),
    );
  }

  LinearGradient _getPriorityGradient() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (widget.todo.isCompleted) {
      return LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isDark
            ? [
          Colors.green.shade900.withValues(alpha: 0.3),
          Colors.green.shade800.withValues(alpha: 0.3),
        ]
            : [
          Colors.green.shade50,
          Colors.green.shade100,
        ],
      );
    }

    switch (widget.todo.priority) {
      case TodoPriority.high:
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [
            Colors.red.shade900.withValues(alpha: 0.2),
            Colors.orange.shade900.withValues(alpha: 0.2),
          ]
              : [
            Colors.red.shade50,
            Colors.orange.shade50,
          ],
        );
      case TodoPriority.medium:
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [
            Colors.orange.shade900.withValues(alpha: 0.2),
            Colors.yellow.shade900.withValues(alpha: 0.2),
          ]
              : [
            Colors.yellow.shade50,
            Colors.orange.shade50,
          ],
        );
      case TodoPriority.low:
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [
            Colors.blue.shade900.withValues(alpha: 0.2),
            Colors.cyan.shade900.withValues(alpha: 0.2),
          ]
              : [
            Colors.blue.shade50,
            Colors.cyan.shade50,
          ],
        );
    }
  }


  void _toggleTimer() {
    setState(() {
      _isTimerRunning = !_isTimerRunning;
    });

    if (_isTimerRunning) {
      _timer = Timer.periodic(const Duration(seconds: 60), (timer) {
        setState(() {
          _sessionMinutes++;
        });
      });
    } else {
      _timer?.cancel();
      if (_sessionMinutes > 0) {
        _stopAndSaveTimer();
      }
    }
  }

  void _stopAndSaveTimer() {
    if (_sessionMinutes > 0) {
      widget.onTimeUpdate(_sessionMinutes);
      setState(() {
        _sessionMinutes = 0;
        _isTimerRunning = false;
      });
      _timer?.cancel();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${_formatTime(_sessionMinutes)} added to task time'),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  String _formatTime(int minutes) {
    if (minutes < 60) {
      return '${minutes}m';
    }
    final hours = minutes ~/ 60;
    final remainingMinutes = minutes % 60;
    return '${hours}h ${remainingMinutes}m';
  }

  String _formatDueDate(DateTime dueDate, String? dueTime) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final taskDate = DateTime(dueDate.year, dueDate.month, dueDate.day);

    String dateStr;
    if (taskDate == today) {
      dateStr = 'Today';
    } else if (taskDate == tomorrow) {
      dateStr = 'Tomorrow';
    } else {
      dateStr = '${dueDate.day}/${dueDate.month}';
    }

    if (dueTime != null) {
      dateStr += ' $dueTime';
    }

    return dateStr;
  }

  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }
}
