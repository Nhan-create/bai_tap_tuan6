import 'package:flutter/material.dart';
import 'todo_model.dart';
import 'database_helper.dart';

class TodoProvider extends ChangeNotifier {
  List<Todo> _todos = [];
  List<Todo> get todos => _todos;

  Future<void> loadTodos() async {
    _todos = await DatabaseHelper.instance.readAllTodos();
    notifyListeners();
  }

  Future<void> addTodo(Todo todo) async {
    await DatabaseHelper.instance.create(todo);
    await loadTodos();
  }

  Future<void> toggleStatus(Todo todo) async {
    final updatedStatus = !todo.isCompleted;
    await DatabaseHelper.instance.updateStatus(todo.id!, updatedStatus);
    await loadTodos();
  }

  Future<void> deleteTodo(int id) async {
    await DatabaseHelper.instance.delete(id);
    await loadTodos();
  }
}
