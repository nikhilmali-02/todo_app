import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/todo_provider.dart';
import '../models/todo_model.dart';
import '../utils/constants.dart';

class AddEditScreen extends StatefulWidget {
  final bool isEdit;
  final TodoModel? todo;

  const AddEditScreen({
    Key? key,
    required this.isEdit,
    this.todo,
  }) : super(key: key);

  @override
  _AddEditScreenState createState() => _AddEditScreenState();
}

class _AddEditScreenState extends State<AddEditScreen> {
  // FIXED: All variables declared as class members
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late TextEditingController _categoryController;

  late TodoPriority _priority;
  DateTime? _dueDate;
  TimeOfDay? _dueTime;
  late bool _isAllDay;

  @override
  void initState() {
    super.initState();

    // Initialize controllers
    _titleController = TextEditingController();
    _descriptionController = TextEditingController();
    _categoryController = TextEditingController();

    // Initialize with existing todo data if editing
    if (widget.isEdit && widget.todo != null) {
      _titleController.text = widget.todo!.title;
      _descriptionController.text = widget.todo!.description ?? '';
      _categoryController.text = widget.todo!.category ?? '';
      _priority = widget.todo!.priority;
      _dueDate = widget.todo!.dueDate;
      _isAllDay = widget.todo!.isAllDay;

      if (widget.todo!.dueTime != null && !_isAllDay) {
        final timeParts = widget.todo!.dueTime!.split(':');
        _dueTime = TimeOfDay(
          hour: int.parse(timeParts[0]),
          minute: int.parse(timeParts[1]),
        );
      }
    } else {
      // Initialize with defaults for new todo
      _priority = TodoPriority.medium;
      _isAllDay = false;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).brightness == Brightness.dark
          ? Theme.of(context).scaffoldBackgroundColor
          : _getPriorityBackgroundColor(),
      appBar: AppBar(
        title: Text(widget.isEdit ? 'Edit Task' : 'Add New Task'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          TextButton(
            onPressed: _saveTask,
            child: Text(
              widget.isEdit ? 'Update' : 'Save',
              style: TextStyle(
                color: AppColors.primaryColor,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTitleField(),
                SizedBox(height: 20),
                _buildDescriptionField(),
                SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(child: _buildPrioritySelector()),
                    SizedBox(width: 16),
                    Expanded(child: _buildCategoryField()),
                  ],
                ),
                SizedBox(height: 20),
                _buildDueDateSection(),
                SizedBox(height: 30),
                if (_titleController.text.isNotEmpty) _buildPreviewCard(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTitleField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Task Title',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Theme.of(context).textTheme.bodyLarge?.color ?? AppColors.textPrimary,
          ),
        ),
        SizedBox(height: 8),
        TextFormField(
          controller: _titleController,
          decoration: InputDecoration(
            hintText: 'Enter task title...',
            filled: true,
            fillColor: Theme.of(context).cardTheme.color?.withValues(alpha: 0.9) ?? Colors.white.withValues(alpha: 0.7),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            prefixIcon: Icon(Icons.task_alt, color: AppColors.primaryColor),
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Please enter a task title';
            }
            return null;
          },
          onChanged: (value) => setState(() {}),
        ),
      ],
    );
  }

  Widget _buildDescriptionField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Description (Optional)',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Theme.of(context).textTheme.bodyLarge?.color ?? AppColors.textPrimary,
          ),
        ),
        SizedBox(height: 8),
        TextFormField(
          controller: _descriptionController,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: 'Add task description...',
            filled: true,
            fillColor: Theme.of(context).cardTheme.color?.withValues(alpha: 0.9) ?? Colors.white.withValues(alpha: 0.7),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            prefixIcon: Padding(
              padding: EdgeInsets.only(bottom: 60),
              child: Icon(Icons.notes, color: AppColors.primaryColor),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPrioritySelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Priority',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Theme.of(context).textTheme.bodyLarge?.color ?? AppColors.textPrimary,
          ),
        ),
        SizedBox(height: 8),
        DropdownButtonFormField<TodoPriority>(
          value: _priority,
          isExpanded: true,  // ✅ Added to prevent overflow
          decoration: InputDecoration(
            filled: true,
            fillColor: Theme.of(context).cardTheme.color?.withValues(alpha: 0.9) ?? Colors.white.withValues(alpha: 0.7),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),  // ✅ Added proper padding
          ),
          items: TodoPriority.values.map((priority) {
            return DropdownMenuItem(
              value: priority,
              child: Row(
                mainAxisSize: MainAxisSize.min,  // ✅ Added to prevent overflow
                children: [
                  Container(
                    width: 12,  // ✅ Fixed: Changed from 6 to 12
                    height: 12,
                    decoration: BoxDecoration(
                      color: priority.color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  SizedBox(width: 8),
                  Flexible(  // ✅ Added Flexible to handle text overflow
                    child: Text(
                      '${priority.displayName} Priority',
                      overflow: TextOverflow.ellipsis,  // ✅ Added overflow handling
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
          onChanged: (priority) {
            if (priority != null) {
              setState(() {
                _priority = priority;
              });
            }
          },
        ),
      ],
    );
  }

  Widget _buildCategoryField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Category (Optional)',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Theme.of(context).textTheme.bodyLarge?.color ?? AppColors.textPrimary,
          ),
        ),
        SizedBox(height: 8),
        TextFormField(
          controller: _categoryController,
          decoration: InputDecoration(
            hintText: 'e.g., Work, Personal...',
            filled: true,
            fillColor: Theme.of(context).cardTheme.color?.withValues(alpha: 0.9) ?? Colors.white.withValues(alpha: 0.7),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            prefixIcon: Icon(Icons.category, color: AppColors.primaryColor),
          ),
        ),
      ],
    );
  }

  Widget _buildDueDateSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Due Date (Optional)',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Theme.of(context).textTheme.bodyLarge?.color ?? AppColors.textPrimary,
          ),
        ),
        SizedBox(height: 8),
        InkWell(
          onTap: _selectDate,
          child: Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).cardTheme.color?.withValues(alpha: 0.9) ??
                  (Theme.of(context).brightness == Brightness.dark
                      ? Colors.grey.shade800
                      : Colors.white.withValues(alpha: 0.7)),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(Icons.calendar_today, color: AppColors.primaryColor),
                SizedBox(width: 12),
                Text(
                  _dueDate == null
                      ? 'Select due date'
                      : _formatDate(_dueDate!),
                  style: TextStyle(
                    color: _dueDate == null
                        ? (Theme.of(context).brightness == Brightness.dark
                        ? Colors.white70
                        : AppColors.textSecondary)
                        : (Theme.of(context).brightness == Brightness.dark
                        ? Colors.white
                        : AppColors.textPrimary),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (_dueDate != null) ...[
          SizedBox(height: 16),
          Row(
            children: [
              Switch(
                value: _isAllDay,
                onChanged: (value) {
                  setState(() {
                    _isAllDay = value;
                    if (_isAllDay) {
                      _dueTime = null;
                    }
                  });
                },
                activeColor: AppColors.primaryColor,
              ),
              SizedBox(width: 8),
              Text(
                'All Day Task',
                style: TextStyle(
                  fontSize: 16,
                  color: Theme.of(context).textTheme.bodyLarge?.color ?? AppColors.textPrimary,
                ),
              ),
            ],
          ),
          if (!_isAllDay) ...[
            SizedBox(height: 16),
            InkWell(
              onTap: _selectTime,
              child: Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardTheme.color?.withValues(alpha: 0.9) ??
                      (Theme.of(context).brightness == Brightness.dark
                          ? Colors.grey.shade800
                          : Colors.white.withValues(alpha: 0.7)),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(Icons.access_time, color: AppColors.primaryColor),
                    SizedBox(width: 12),
                    Text(
                      _dueTime == null
                          ? 'Select time'
                          : _dueTime!.format(context),
                      style: TextStyle(
                        color: _dueTime == null
                            ? (Theme.of(context).brightness == Brightness.dark
                            ? Colors.white70
                            : AppColors.textSecondary)
                            : (Theme.of(context).brightness == Brightness.dark
                            ? Colors.white
                            : AppColors.textPrimary),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ],
    );
  }

  Widget _buildPreviewCard() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Preview:',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Theme.of(context).textTheme.bodyLarge?.color ?? AppColors.textPrimary,
          ),
        ),
        SizedBox(height: 12),
        Card(
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _titleController.text,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).textTheme.bodyLarge?.color ?? AppColors.textPrimary,
                  ),
                ),
                if (_descriptionController.text.isNotEmpty) ...[
                  SizedBox(height: 8),
                  Text(
                    _descriptionController.text,
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
                SizedBox(height: 12),
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: _priority.color.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${_priority.displayName} Priority',
                        style: TextStyle(
                          fontSize: 12,
                          color: _priority.color,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (_categoryController.text.isNotEmpty) ...[
                      SizedBox(width: 8),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primaryColor.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          _categoryController.text,
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.primaryColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                if (_dueDate != null) ...[
                  SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.schedule, size: 16, color: AppColors.textSecondary),
                      SizedBox(width: 4),
                      Text(
                        'Due: ${_formatDate(_dueDate!)}${!_isAllDay && _dueTime != null ? ' at ${_dueTime!.format(context)}' : ''}${_isAllDay ? ' (All Day)' : ''}',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Color _getPriorityBackgroundColor() {
    // Add this check at the beginning
    if (Theme.of(context).brightness == Brightness.dark) {
      return Theme.of(context).scaffoldBackgroundColor;
    }

    // Keep existing switch statement
    switch (_priority) {
      case TodoPriority.high:
        return Color(0xFFFEF2F2);
      case TodoPriority.medium:
        return Color(0xFFFFFBEB);
      case TodoPriority.low:
        return Color(0xFFEFF6FF);
    }
  }


  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  Future<void> _selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: Theme.of(context),
          child: child!,
        );
      },
    );

    if (date != null && mounted) {  // ✅ Add mounted check
      setState(() {
        _dueDate = date;
      });
    }
  }



  Future<void> _selectTime() async {
    // Convert current time to 12-hour format
    int currentHour = _dueTime?.hour ?? TimeOfDay.now().hour;
    int selectedHour = currentHour > 12 ? currentHour - 12 : (currentHour == 0 ? 12 : currentHour);
    int selectedMinute = _dueTime?.minute ?? TimeOfDay.now().minute;
    String selectedPeriod = currentHour >= 12 ? 'PM' : 'AM';

    await showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Select Time'),
              content: SizedBox(
                height: 150,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Hour selector (1-12)
                        Container(
                          width: 70,
                          child: DropdownButton<int>(
                            value: selectedHour,
                            isExpanded: true,
                            items: List.generate(12, (index) {
                              int hour = index + 1; // 1 to 12
                              return DropdownMenuItem(
                                value: hour,
                                child: Center(
                                  child: Text(
                                    hour.toString().padLeft(2, '0'),
                                    style: const TextStyle(fontSize: 18),
                                  ),
                                ),
                              );
                            }),
                            onChanged: (value) {
                              setDialogState(() {
                                selectedHour = value ?? 1;
                              });
                            },
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 8),
                          child: Text(
                            ':',
                            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                          ),
                        ),
                        // Minute selector (0-59)
                        Container(
                          width: 70,
                          child: DropdownButton<int>(
                            value: selectedMinute,
                            isExpanded: true,
                            items: List.generate(60, (index) {
                              return DropdownMenuItem(
                                value: index,
                                child: Center(
                                  child: Text(
                                    index.toString().padLeft(2, '0'),
                                    style: const TextStyle(fontSize: 18),
                                  ),
                                ),
                              );
                            }),
                            onChanged: (value) {
                              setDialogState(() {
                                selectedMinute = value ?? 0;
                              });
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        // AM/PM selector
                        Container(
                          width: 70,
                          child: DropdownButton<String>(
                            value: selectedPeriod,
                            isExpanded: true,
                            items: ['AM', 'PM'].map((period) {
                              return DropdownMenuItem(
                                value: period,
                                child: Center(
                                  child: Text(
                                    period,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setDialogState(() {
                                selectedPeriod = value ?? 'AM';
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () {
                    // Convert 12-hour format back to 24-hour format
                    int hour24 = selectedHour;
                    if (selectedPeriod == 'PM' && selectedHour != 12) {
                      hour24 = selectedHour + 12;
                    } else if (selectedPeriod == 'AM' && selectedHour == 12) {
                      hour24 = 0;
                    }

                    if (mounted) {
                      setState(() {
                        _dueTime = TimeOfDay(
                          hour: hour24,
                          minute: selectedMinute,
                        );
                      });
                    }
                    Navigator.pop(context);
                  },
                  child: const Text('OK'),
                ),
              ],
            );
          },
        );
      },
    );
  }






  void _saveTask() {
    if (_formKey.currentState?.validate() ?? false) {
      final todoProvider = Provider.of<TodoProvider>(context, listen: false);

      final todo = TodoModel(
        id: widget.todo?.id ?? '',
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
        priority: _priority,
        category: _categoryController.text.trim().isEmpty
            ? null
            : _categoryController.text.trim(),
        dueDate: _dueDate,
        dueTime: _isAllDay || _dueTime == null
            ? null
            : '${_dueTime!.hour.toString().padLeft(2, '0')}:${_dueTime!.minute.toString().padLeft(2, '0')}',
        isAllDay: _isAllDay,
        isCompleted: widget.todo?.isCompleted ?? false,
        timeSpent: widget.todo?.timeSpent ?? 0,
        createdAt: widget.todo?.createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
      );

      if (widget.isEdit) {
        todoProvider.updateTodo(todo);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Task updated successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        todoProvider.addTodo(todo);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Task created successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }

      Navigator.pop(context);
    }
  }
}
