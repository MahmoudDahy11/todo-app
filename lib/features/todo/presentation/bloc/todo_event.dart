import 'package:equatable/equatable.dart';
import 'package:todo_app/features/todo/domain/entities/todo_entity.dart';

abstract class TodoEvent extends Equatable {
  const TodoEvent();

  @override
  List<Object?> get props => [];
}

class LoadTodosEvent extends TodoEvent {}

class AddTodoEvent extends TodoEvent {
  final String title;
  final String description;
  final TodoPriority priority;
  final String category;
  final DateTime? dueDate;

  const AddTodoEvent({
    required this.title,
    this.description = '',
    this.priority = TodoPriority.medium,
    this.category = 'General',
    this.dueDate,
  });

  @override
  List<Object?> get props => [title, description, priority, category, dueDate];
}

class UpdateTodoEvent extends TodoEvent {
  final TodoEntity todo;

  const UpdateTodoEvent(this.todo);

  @override
  List<Object?> get props => [todo];
}

class DeleteTodoEvent extends TodoEvent {
  final String id;

  const DeleteTodoEvent(this.id);

  @override
  List<Object?> get props => [id];
}

class ToggleTodoEvent extends TodoEvent {
  final String id;

  const ToggleTodoEvent(this.id);

  @override
  List<Object?> get props => [id];
}

class DeleteCompletedTodosEvent extends TodoEvent {}

class FilterTodosEvent extends TodoEvent {
  final TodoFilter filter;

  const FilterTodosEvent(this.filter);

  @override
  List<Object?> get props => [filter];
}

class SearchTodosEvent extends TodoEvent {
  final String query;

  const SearchTodosEvent(this.query);

  @override
  List<Object?> get props => [query];
}
