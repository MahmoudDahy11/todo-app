import 'package:dartz/dartz.dart';
import 'package:todo_app/core/error/failures.dart';
import 'package:todo_app/features/todo/domain/entities/todo_entity.dart';

abstract class TodoRepository {
  Future<Either<Failure, List<TodoEntity>>> getAllTodos();
  Future<Either<Failure, TodoEntity>> getTodoById(String id);
  Future<Either<Failure, Unit>> addTodo(TodoEntity todo);
  Future<Either<Failure, Unit>> updateTodo(TodoEntity todo);
  Future<Either<Failure, Unit>> deleteTodo(String id);
  Future<Either<Failure, Unit>> toggleTodo(String id);
  Future<Either<Failure, Unit>> deleteCompletedTodos();
}
