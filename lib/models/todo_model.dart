import 'package:flutter/material.dart';

enum TodoPriority {
  low,
  medium,
  high,
}

class TodoModel {
  final String id;
  final String title;
  final String? description;
  final bool isCompleted;
  final DateTime createdAt;
  final DateTime updatedAt;
  final TodoPriority priority;
  final String? category;
  final DateTime? dueDate;
  final String? dueTime;
  final bool isAllDay;
  final int timeSpent;

  TodoModel({
    required this.id,
    required this.title,
    this.description,
    this.isCompleted = false,
    required this.createdAt,
    required this.updatedAt,
    this.priority = TodoPriority.medium,
    this.category,
    this.dueDate,
    this.dueTime,
    this.isAllDay = false,
    this.timeSpent = 0,
  });

  TodoModel copyWith({
    String? id,
    String? title,
    String? description,
    bool? isCompleted,
    DateTime? createdAt,
    DateTime? updatedAt,
    TodoPriority? priority,
    String? category,
    DateTime? dueDate,
    String? dueTime,
    bool? isAllDay,
    int? timeSpent,
  }) {
    return TodoModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      priority: priority ?? this.priority,
      category: category ?? this.category,
      dueDate: dueDate ?? this.dueDate,
      dueTime: dueTime ?? this.dueTime,
      isAllDay: isAllDay ?? this.isAllDay,
      timeSpent: timeSpent ?? this.timeSpent,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'isCompleted': isCompleted,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'priority': priority.name,
      'category': category,
      'dueDate': dueDate?.toIso8601String(),
      'dueTime': dueTime,
      'isAllDay': isAllDay,
      'timeSpent': timeSpent,
    };
  }

  factory TodoModel.fromJson(Map<String, dynamic> json) {
    return TodoModel(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      isCompleted: json['isCompleted'] as bool? ?? false,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      priority: TodoPriority.values.firstWhere(
            (e) => e.name == json['priority'],
        orElse: () => TodoPriority.medium,
      ),
      category: json['category'] as String?,
      dueDate: json['dueDate'] != null ? DateTime.parse(json['dueDate']) : null,
      dueTime: json['dueTime'] as String?,
      isAllDay: json['isAllDay'] as bool? ?? false,
      timeSpent: json['timeSpent'] as int? ?? 0,
    );
  }
}

// FIXED: Added complete TodoPriority Extension with color, displayName, and icon
extension TodoPriorityExtension on TodoPriority {
  String get displayName {
    switch (this) {
      case TodoPriority.low:
        return 'Low';
      case TodoPriority.medium:
        return 'Medium';
      case TodoPriority.high:
        return 'High';
    }
  }

  Color get color {
    switch (this) {
      case TodoPriority.low:
        return const Color(0xFF3B82F6);    // Blue
      case TodoPriority.medium:
        return const Color(0xFFF59E0B);    // Orange
      case TodoPriority.high:
        return const Color(0xFFDC2626);    // Red
    }
  }

  IconData get icon {
    switch (this) {
      case TodoPriority.low:
        return Icons.low_priority;
      case TodoPriority.medium:
        return Icons.remove;
      case TodoPriority.high:
        return Icons.priority_high;
    }
  }
}
