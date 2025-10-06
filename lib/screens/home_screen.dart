import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/todo_provider.dart';
import '../models/todo_model.dart';
import '../widgets/todo_card.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/search_bar.dart';
import '../widgets/filter_chips.dart';
import '../widgets/stats_overview.dart';
import '../screens/add_edit_screen.dart';
import '../screens/stats_screen.dart';
import '../screens/settings_screen.dart';
import '../utils/constants.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TodoProvider>(context, listen: false).initialize();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TodoProvider>(
      builder: (context, todoProvider, child) {
        return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          body: CustomScrollView(
            slivers: [
              CustomAppBar(
                onStatsPressed: () => _navigateToStats(context),
                onSettingsPressed: () => _navigateToSettings(context),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 20),
                      CustomSearchBar(
                        searchTerm: todoProvider.searchTerm,
                        onChanged: todoProvider.setSearchTerm,
                      ),
                      SizedBox(height: 20),
                      FilterChips(
                        statusFilter: todoProvider.statusFilter,
                        priorityFilter: todoProvider.priorityFilter,
                        onStatusChanged: todoProvider.setStatusFilter,
                        onPriorityChanged: todoProvider.setPriorityFilter,
                      ),
                      SizedBox(height: 20),
                      if (todoProvider.allTodos.isNotEmpty)
                        StatsOverview(
                          activeCount: todoProvider.activeCount,
                          completedCount: todoProvider.completedCount,
                        ),
                      SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
              _buildTodoList(context, todoProvider),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () => _navigateToAddTodo(context),
            backgroundColor: AppColors.primaryColor,
            child: Icon(Icons.add, size: 28, color: Colors.white),
            elevation: 8,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTodoList(BuildContext context, TodoProvider todoProvider) {
    if (todoProvider.todos.isEmpty) {
      return SliverFillRemaining(
        child: _buildEmptyState(context, todoProvider),
      );
    }

    return SliverList(
      delegate: SliverChildBuilderDelegate(
            (context, index) {
          final todo = todoProvider.todos[index];
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 4),
            child: TodoCard(
              todo: todo,
              onToggleComplete: () => todoProvider.toggleComplete(todo.id),
              onEdit: () => _navigateToEditTodo(context, todo),
              onDelete: () => todoProvider.deleteTodo(todo.id),
              onTimeUpdate: (minutes) => todoProvider.updateTimeSpent(todo.id, minutes),
            ),
          );
        },
        childCount: todoProvider.todos.length,
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, TodoProvider todoProvider) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(40),
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.primaryColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  todoProvider.allTodos.isEmpty ? Icons.task_alt : Icons.search_off,
                  size: 64,
                  color: AppColors.primaryColor,
                ),
              ),
              SizedBox(height: 24),
              Text(
                todoProvider.allTodos.isEmpty ? 'No tasks yet' : 'No matching tasks',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(height: 12),
              Text(
                todoProvider.allTodos.isEmpty
                    ? 'Create your first task to get started'
                    : 'Try adjusting your search or filters',
                style: TextStyle(
                  fontSize: 16,
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              if (todoProvider.allTodos.isEmpty) ...[
                SizedBox(height: 32),
                ElevatedButton.icon(
                  onPressed: () => _navigateToAddTodo(context),
                  icon: Icon(Icons.add),
                  label: Text('Add Your First Task'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryColor,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _navigateToAddTodo(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddEditScreen(isEdit: false),
      ),
    );
  }

  void _navigateToEditTodo(BuildContext context, TodoModel todo) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddEditScreen(isEdit: true, todo: todo),
      ),
    );
  }

  void _navigateToStats(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => StatsScreen()),
    );
  }

  void _navigateToSettings(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => SettingsScreen()),
    );
  }
}
