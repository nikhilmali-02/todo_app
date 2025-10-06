import 'package:flutter/material.dart';
import '../models/todo_model.dart';
import '../utils/constants.dart';

class FilterChips extends StatelessWidget {
  final String statusFilter;
  final TodoPriority? priorityFilter;
  final ValueChanged<String> onStatusChanged;
  final ValueChanged<TodoPriority?> onPriorityChanged;

  const FilterChips({
    Key? key,
    required this.statusFilter,
    required this.priorityFilter,
    required this.onStatusChanged,
    required this.onPriorityChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Filters',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Theme.of(context).textTheme.bodyLarge?.color ?? AppColors.textPrimary,
          ),
        ),
        SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildStatusChips(),
              SizedBox(width: 16),
              _buildPriorityChips(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatusChips() {
    return Row(
      children: [
        _StatusChip(
          label: 'All',
          icon: Icons.list_alt,
          isSelected: statusFilter == 'all',
          onTap: () => onStatusChanged('all'),
        ),
        SizedBox(width: 8),
        _StatusChip(
          label: 'Active',
          icon: Icons.pending_actions,
          isSelected: statusFilter == 'active',
          onTap: () => onStatusChanged('active'),
          color: AppColors.warningColor,
        ),
        SizedBox(width: 8),
        _StatusChip(
          label: 'Completed',
          icon: Icons.check_circle,
          isSelected: statusFilter == 'completed',
          onTap: () => onStatusChanged('completed'),
          color: AppColors.successColor,
        ),
      ],
    );
  }

  Widget _buildPriorityChips() {
    return Row(
      children: [
        _PriorityChip(
          priority: null,
          label: 'All Priority',
          isSelected: priorityFilter == null,
          onTap: () => onPriorityChanged(null),
        ),
        SizedBox(width: 8),
        ...TodoPriority.values.map((priority) {
          return Padding(
            padding: EdgeInsets.only(right: 8),
            child: _PriorityChip(
              priority: priority,
              label: priority.displayName,
              isSelected: priorityFilter == priority,
              onTap: () => onPriorityChanged(priority),
            ),
          );
        }).toList(),
      ],
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;
  final Color? color;

  const _StatusChip({
    Key? key,
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
    this.color,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final chipColor = color ?? AppColors.primaryColor;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? chipColor
              : (Theme.of(context).brightness == Brightness.dark
              ? Colors.grey.shade800
              : Colors.white),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? chipColor : AppColors.textSecondary.withOpacity(0.2),
            width: 1,
          ),
          boxShadow: isSelected
              ? [
            BoxShadow(
              color: chipColor.withOpacity(0.3),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ]
              : [],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: isSelected
              ? Colors.white
                  : (Theme.of(context).brightness == Brightness.dark ? Colors.white : chipColor),
            ),
            SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isSelected
                ? Colors.white
                : (Theme.of(context).brightness == Brightness.dark ? Colors.white : chipColor),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PriorityChip extends StatelessWidget {
  final TodoPriority? priority;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _PriorityChip({
    Key? key,
    required this.priority,
    required this.label,
    required this.isSelected,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final chipColor = priority?.color ?? AppColors.textSecondary;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? chipColor
              : (Theme.of(context).brightness == Brightness.dark
              ? Colors.grey.shade800
              : Colors.white),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? chipColor : chipColor.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: isSelected
            ? Colors.white
            : (Theme.of(context).brightness == Brightness.dark ? Colors.white : chipColor),
          ),
        ),
      ),
    );
  }
}
