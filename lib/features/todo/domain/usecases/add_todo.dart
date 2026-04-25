import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:todo_app/core/error/failures.dart';
import 'package:todo_app/core/usecases/usecase.dart';
import 'package:todo_app/features/todo/domain/entities/todo_entity.dart';
import 'package:todo_app/features/todo/domain/repositories/todo_repository.dart';

class AddTodo extends UseCase<Unit, AddTodoParams> {
  final TodoRepository repository;

  AddTodo(this.repository);

  @override
  Future<Either<Failure, Unit>> call(AddTodoParams params) {
    return repository.addTodo(params.todo);
  }
}

class AddTodoParams extends Equatable {
  final TodoEntity todo;

  const AddTodoParams(this.todo);

  @override
  List<Object?> get props => [todo];
}
