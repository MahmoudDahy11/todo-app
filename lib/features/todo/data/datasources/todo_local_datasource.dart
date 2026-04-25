import 'package:hive/hive.dart';
import 'package:todo_app/core/error/exceptions.dart';
import 'package:todo_app/features/todo/data/models/todo_model.dart';

abstract class TodoLocalDataSource {
  Future<List<TodoModel>> getAllTodos();
  Future<TodoModel> getTodoById(String id);
  Future<void> addTodo(TodoModel todo);
  Future<void> updateTodo(TodoModel todo);
  Future<void> deleteTodo(String id);
  Future<void> toggleTodo(String id);
  Future<void> deleteCompletedTodos();
}

class TodoLocalDataSourceImpl implements TodoLocalDataSource {
  static const String boxName = 'todos';

  final Box<TodoModel> _box;

  TodoLocalDataSourceImpl(this._box);

  @override
  Future<List<TodoModel>> getAllTodos() async {
    try {
      return _box.values.toList();
    } catch (e) {
      throw CacheException('Failed to get todos: $e');
    }
  }

  @override
  Future<TodoModel> getTodoById(String id) async {
    try {
      final todo = _box.get(id);
      if (todo == null) {
        throw const CacheException('Todo not found');
      }
      return todo;
    } catch (e) {
      if (e is CacheException) rethrow;
      throw CacheException('Failed to get todo: $e');
    }
  }

  @override
  Future<void> addTodo(TodoModel todo) async {
    try {
      await _box.put(todo.id, todo);
    } catch (e) {
      throw CacheException('Failed to add todo: $e');
    }
  }

  @override
  Future<void> updateTodo(TodoModel todo) async {
    try {
      if (!_box.containsKey(todo.id)) {
        throw const CacheException('Todo not found');
      }
      await _box.put(todo.id, todo);
    } catch (e) {
      if (e is CacheException) rethrow;
      throw CacheException('Failed to update todo: $e');
    }
  }

  @override
  Future<void> deleteTodo(String id) async {
    try {
      await _box.delete(id);
    } catch (e) {
      throw CacheException('Failed to delete todo: $e');
    }
  }

  @override
  Future<void> toggleTodo(String id) async {
    try {
      final todo = _box.get(id);
      if (todo == null) {
        throw const CacheException('Todo not found');
      }
      final toggled = TodoModel(
        id: todo.id,
        title: todo.title,
        description: todo.description,
        isCompleted: !todo.isCompleted,
        createdAt: todo.createdAt,
        dueDate: todo.dueDate,
        priority: todo.priority,
        category: todo.category,
      );
      await _box.put(id, toggled);
    } catch (e) {
      if (e is CacheException) rethrow;
      throw CacheException('Failed to toggle todo: $e');
    }
  }

  @override
  Future<void> deleteCompletedTodos() async {
    try {
      final completedKeys = _box.keys.where((key) {
        final todo = _box.get(key);
        return todo != null && todo.isCompleted;
      }).toList();
      await _box.deleteAll(completedKeys);
    } catch (e) {
      throw CacheException('Failed to delete completed todos: $e');
    }
  }
}
