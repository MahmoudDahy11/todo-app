import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import 'package:todo_app/core/usecases/usecase.dart';
import 'package:todo_app/features/todo/domain/entities/todo_entity.dart';
import 'package:todo_app/features/todo/domain/usecases/add_todo.dart';
import 'package:todo_app/features/todo/domain/usecases/delete_completed_todos.dart';
import 'package:todo_app/features/todo/domain/usecases/delete_todo.dart';
import 'package:todo_app/features/todo/domain/usecases/get_all_todos.dart';
import 'package:todo_app/features/todo/domain/usecases/toggle_todo.dart';
import 'package:todo_app/features/todo/domain/usecases/update_todo.dart';
import 'todo_event.dart';
import 'todo_state.dart';

class TodoBloc extends Bloc<TodoEvent, TodoState> {
  final GetAllTodos getAllTodos;
  final AddTodo addTodo;
  final UpdateTodo updateTodo;
  final DeleteTodo deleteTodo;
  final ToggleTodo toggleTodo;
  final DeleteCompletedTodos deleteCompletedTodos;

  final _uuid = const Uuid();

  TodoBloc({
    required this.getAllTodos,
    required this.addTodo,
    required this.updateTodo,
    required this.deleteTodo,
    required this.toggleTodo,
    required this.deleteCompletedTodos,
  }) : super(TodoInitial()) {
    on<LoadTodosEvent>(_onLoadTodos);
    on<AddTodoEvent>(_onAddTodo);
    on<UpdateTodoEvent>(_onUpdateTodo);
    on<DeleteTodoEvent>(_onDeleteTodo);
    on<ToggleTodoEvent>(_onToggleTodo);
    on<DeleteCompletedTodosEvent>(_onDeleteCompletedTodos);
    on<FilterTodosEvent>(_onFilterTodos);
    on<SearchTodosEvent>(_onSearchTodos);
  }

  Future<void> _onLoadTodos(
    LoadTodosEvent event,
    Emitter<TodoState> emit,
  ) async {
    emit(TodoLoading());
    final result = await getAllTodos(NoParams());
    result.fold(
      (failure) => emit(TodoError(failure.message)),
      (todos) => emit(TodoLoaded(
        todos: todos,
        filteredTodos: todos,
      )),
    );
  }

  Future<void> _onAddTodo(
    AddTodoEvent event,
    Emitter<TodoState> emit,
  ) async {
    final todo = TodoEntity(
      id: _uuid.v4(),
      title: event.title,
      description: event.description,
      priority: event.priority,
      category: event.category,
      createdAt: DateTime.now(),
      dueDate: event.dueDate,
    );

    final result = await addTodo(AddTodoParams(todo));
    result.fold(
      (failure) => emit(TodoError(failure.message)),
      (_) => add(LoadTodosEvent()),
    );
  }

  Future<void> _onUpdateTodo(
    UpdateTodoEvent event,
    Emitter<TodoState> emit,
  ) async {
    final result = await updateTodo(UpdateTodoParams(event.todo));
    result.fold(
      (failure) => emit(TodoError(failure.message)),
      (_) => add(LoadTodosEvent()),
    );
  }

  Future<void> _onDeleteTodo(
    DeleteTodoEvent event,
    Emitter<TodoState> emit,
  ) async {
    final result = await deleteTodo(DeleteTodoParams(event.id));
    result.fold(
      (failure) => emit(TodoError(failure.message)),
      (_) => add(LoadTodosEvent()),
    );
  }

  Future<void> _onToggleTodo(
    ToggleTodoEvent event,
    Emitter<TodoState> emit,
  ) async {
    final result = await toggleTodo(ToggleTodoParams(event.id));
    result.fold(
      (failure) => emit(TodoError(failure.message)),
      (_) {
        if (state is TodoLoaded) {
          final currentState = state as TodoLoaded;
          add(LoadTodosEvent());
          // Preserve filter after reload
          if (currentState.currentFilter != TodoFilter.all) {
            add(FilterTodosEvent(currentState.currentFilter));
          }
        }
      },
    );
  }

  Future<void> _onDeleteCompletedTodos(
    DeleteCompletedTodosEvent event,
    Emitter<TodoState> emit,
  ) async {
    final result = await deleteCompletedTodos(NoParams());
    result.fold(
      (failure) => emit(TodoError(failure.message)),
      (_) => add(LoadTodosEvent()),
    );
  }

  void _onFilterTodos(
    FilterTodosEvent event,
    Emitter<TodoState> emit,
  ) {
    if (state is TodoLoaded) {
      final currentState = state as TodoLoaded;
      final filtered = _applyFilter(
        currentState.todos,
        event.filter,
        currentState.searchQuery,
      );
      emit(currentState.copyWith(
        filteredTodos: filtered,
        currentFilter: event.filter,
      ));
    }
  }

  void _onSearchTodos(
    SearchTodosEvent event,
    Emitter<TodoState> emit,
  ) {
    if (state is TodoLoaded) {
      final currentState = state as TodoLoaded;
      final filtered = _applyFilter(
        currentState.todos,
        currentState.currentFilter,
        event.query,
      );
      emit(currentState.copyWith(
        filteredTodos: filtered,
        searchQuery: event.query,
      ));
    }
  }

  List<TodoEntity> _applyFilter(
    List<TodoEntity> todos,
    TodoFilter filter,
    String query,
  ) {
    var result = todos;

    switch (filter) {
      case TodoFilter.active:
        result = result.where((t) => !t.isCompleted).toList();
      case TodoFilter.completed:
        result = result.where((t) => t.isCompleted).toList();
      case TodoFilter.all:
        break;
    }

    if (query.isNotEmpty) {
      final lowerQuery = query.toLowerCase();
      result = result.where((t) {
        return t.title.toLowerCase().contains(lowerQuery) ||
            t.description.toLowerCase().contains(lowerQuery) ||
            t.category.toLowerCase().contains(lowerQuery);
      }).toList();
    }

    return result;
  }
}
