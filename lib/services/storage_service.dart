import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/todo_model.dart';

class StorageService {
  static const String _todosKey = 'todos';
  static const String _darkModeKey = 'dark_mode';

  Future<List<TodoModel>> loadTodos() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final todosString = prefs.getString(_todosKey);

      if (todosString == null || todosString.isEmpty) {
        return [];
      }

      final List<dynamic> todosJson = json.decode(todosString);
      return todosJson.map((json) => TodoModel.fromJson(json)).toList();
    } catch (e) {
      print('Error loading todos: $e');
      return [];
    }
  }

  Future<void> saveTodos(List<TodoModel> todos) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final todosJson = todos.map((todo) => todo.toJson()).toList();
      await prefs.setString(_todosKey, json.encode(todosJson));
    } catch (e) {
      print('Error saving todos: $e');
      rethrow;
    }
  }

  Future<bool> loadDarkMode() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_darkModeKey) ?? false;
    } catch (e) {
      print('Error loading dark mode preference: $e');
      return false;
    }
  }

  Future<void> saveDarkMode(bool isDarkMode) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_darkModeKey, isDarkMode);
    } catch (e) {
      print('Error saving dark mode preference: $e');
      rethrow;
    }
  }

  Future<void> clearAllData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
    } catch (e) {
      print('Error clearing data: $e');
      rethrow;
    }
  }
}
