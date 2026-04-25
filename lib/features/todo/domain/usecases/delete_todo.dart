import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:todo_app/core/error/failures.dart';
import 'package:todo_app/core/usecases/usecase.dart';
import 'package:todo_app/features/todo/domain/repositories/todo_repository.dart';

class DeleteTodo extends UseCase<Unit, DeleteTodoParams> {
  final TodoRepository repository;

  DeleteTodo(this.repository);

  @override
  Future<Either<Failure, Unit>> call(DeleteTodoParams params) {
    return repository.deleteTodo(params.id);
  }
}

class DeleteTodoParams extends Equatable {
  final String id;

  const DeleteTodoParams(this.id);

  @override
  List<Object?> get props => [id];
}
