import 'package:equatable/equatable.dart';
import 'package:todo_app/features/todo/domain/entities/todo_entity.dart';

abstract class TodoState extends Equatable {
  const TodoState();

  @override
  List<Object?> get props => [];
}

class TodoInitial extends TodoState {}

class TodoLoading extends TodoState {}

class TodoLoaded extends TodoState {
  final List<TodoEntity> todos;
  final List<TodoEntity> filteredTodos;
  final TodoFilter currentFilter;
  final String searchQuery;

  const TodoLoaded({
    required this.todos,
    required this.filteredTodos,
    this.currentFilter = TodoFilter.all,
    this.searchQuery = '',
  });

  int get activeCount => todos.where((t) => !t.isCompleted).length;
  int get completedCount => todos.where((t) => t.isCompleted).length;

  TodoLoaded copyWith({
    List<TodoEntity>? todos,
    List<TodoEntity>? filteredTodos,
    TodoFilter? currentFilter,
    String? searchQuery,
  }) {
    return TodoLoaded(
      todos: todos ?? this.todos,
      filteredTodos: filteredTodos ?? this.filteredTodos,
      currentFilter: currentFilter ?? this.currentFilter,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  @override
  List<Object?> get props => [todos, filteredTodos, currentFilter, searchQuery];
}

class TodoError extends TodoState {
  final String message;

  const TodoError(this.message);

  @override
  List<Object?> get props => [message];
}
