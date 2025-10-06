import 'package:flutter/foundation.dart';
import '../models/todo_model.dart';
import '../services/storage_service.dart';

class TodoProvider extends ChangeNotifier {
  List<TodoModel> _todos = [];
  String _searchTerm = '';
  String _statusFilter = 'all';
  TodoPriority? _priorityFilter;
  bool _isDarkMode = false;
  final StorageService _storageService = StorageService();

  List<TodoModel> get todos {
    List<TodoModel> filtered = _todos.where((todo) {
      final matchesSearch = todo.title.toLowerCase().contains(_searchTerm.toLowerCase()) ||
          (todo.description?.toLowerCase().contains(_searchTerm.toLowerCase()) ?? false);

      final matchesStatus = _statusFilter == 'all' ||
          (_statusFilter == 'completed' && todo.isCompleted) || // Fixed: changed to 'isCompleted'
          (_statusFilter == 'active' && !todo.isCompleted); // Fixed: changed to 'isCompleted'

      final matchesPriority = _priorityFilter == null || todo.priority == _priorityFilter;

      return matchesSearch && matchesStatus && matchesPriority;
    }).toList();

    // Sort by priority first, then by completion status, then by creation date
    filtered.sort((a, b) {
      final priorityOrder = {
        TodoPriority.high: 3,
        TodoPriority.medium: 2,
        TodoPriority.low: 1,
      };

      final priorityDiff = priorityOrder[b.priority]! - priorityOrder[a.priority]!;
      if (priorityDiff != 0) return priorityDiff;

      if (a.isCompleted != b.isCompleted) return a.isCompleted ? 1 : -1; // Fixed: changed to 'isCompleted'

      return b.createdAt.compareTo(a.createdAt);
    });

    return filtered;
  }

  List<TodoModel> get allTodos => _todos;

  int get totalTodos => _todos.length;
  int get completedCount => _todos.where((todo) => todo.isCompleted).length; // Fixed: changed to 'isCompleted'
  int get activeCount => _todos.where((todo) => !todo.isCompleted).length; // Fixed: changed to 'isCompleted'
  int get totalTimeSpent => _todos.fold(0, (sum, todo) => sum + todo.timeSpent);
  double get completionRate => totalTodos == 0 ? 0 : (completedCount / totalTodos) * 100;

  String get searchTerm => _searchTerm;
  String get statusFilter => _statusFilter;
  TodoPriority? get priorityFilter => _priorityFilter;
  bool get isDarkMode => _isDarkMode;

  Future<void> initialize() async {
    await loadTodos();
    await loadPreferences();
  }

  Future<void> loadTodos() async {
    try {
      _todos = await _storageService.loadTodos();
      if (_todos.isEmpty) {
        _initializeSampleData();
      }
    } catch (e) {
      print('Error loading todos: $e');
      _initializeSampleData();
    }
    notifyListeners();
  }

  Future<void> saveTodos() async {
    try {
      await _storageService.saveTodos(_todos);
    } catch (e) {
      print('Error saving todos: $e');
    }
  }

  Future<void> loadPreferences() async {
    try {
      _isDarkMode = await _storageService.loadDarkMode();
    } catch (e) {
      print('Error loading preferences: $e');
    }
    notifyListeners();
  }

  Future<void> savePreferences() async {
    try {
      await _storageService.saveDarkMode(_isDarkMode);
    } catch (e) {
      print('Error saving preferences: $e');
    }
  }

  void _initializeSampleData() {
    final now = DateTime.now();
    _todos = [];
  }

  String _generateId() {
    return '${DateTime.now().millisecondsSinceEpoch}_${DateTime.now().microsecond}';
  }

  Future<void> addTodo(TodoModel todo) async {
    final newTodo = todo.copyWith(
      id: _generateId(),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    _todos.insert(0, newTodo);
    await saveTodos();
    notifyListeners();
  }

  Future<void> updateTodo(TodoModel updatedTodo) async {
    final index = _todos.indexWhere((todo) => todo.id == updatedTodo.id);
    if (index != -1) {
      _todos[index] = updatedTodo.copyWith(updatedAt: DateTime.now());
      await saveTodos();
      notifyListeners();
    }
  }

  // Fixed: Added missing method
  Future<void> toggleTodoStatus(String id) async {
    final index = _todos.indexWhere((todo) => todo.id == id);
    if (index != -1) {
      _todos[index] = _todos[index].copyWith(
        isCompleted: !_todos[index].isCompleted, // Fixed: changed to 'isCompleted'
        updatedAt: DateTime.now(),
      );
      await saveTodos();
      notifyListeners();
    }
  }

  Future<void> toggleComplete(String id) async {
    final index = _todos.indexWhere((todo) => todo.id == id);
    if (index != -1) {
      _todos[index] = _todos[index].copyWith(
        isCompleted: !_todos[index].isCompleted, // Fixed: changed to 'isCompleted'
        updatedAt: DateTime.now(),
      );
      await saveTodos();
      notifyListeners();
    }
  }

  Future<void> deleteTodo(String id) async {
    _todos.removeWhere((todo) => todo.id == id);
    await saveTodos();
    notifyListeners();
  }

  Future<void> updateTimeSpent(String id, int minutes) async {
    final index = _todos.indexWhere((todo) => todo.id == id);
    if (index != -1) {
      _todos[index] = _todos[index].copyWith(
        timeSpent: _todos[index].timeSpent + minutes,
        updatedAt: DateTime.now(),
      );
      await saveTodos();
      notifyListeners();
    }
  }

  void setSearchTerm(String term) {
    _searchTerm = term;
    notifyListeners();
  }

  void setStatusFilter(String filter) {
    _statusFilter = filter;
    notifyListeners();
  }

  void setPriorityFilter(TodoPriority? priority) {
    _priorityFilter = priority;
    notifyListeners();
  }

  Future<void> toggleDarkMode() async {
    _isDarkMode = !_isDarkMode;
    await savePreferences();
    notifyListeners();
  }

  Future<void> clearAllTodos() async {
    _todos.clear();
    await saveTodos();
    notifyListeners();
  }
}
