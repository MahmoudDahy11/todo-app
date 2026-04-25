import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:todo_app/core/error/failures.dart';
import 'package:todo_app/core/usecases/usecase.dart';
import 'package:todo_app/features/todo/domain/repositories/todo_repository.dart';

class ToggleTodo extends UseCase<Unit, ToggleTodoParams> {
  final TodoRepository repository;

  ToggleTodo(this.repository);

  @override
  Future<Either<Failure, Unit>> call(ToggleTodoParams params) {
    return repository.toggleTodo(params.id);
  }
}

class ToggleTodoParams extends Equatable {
  final String id;

  const ToggleTodoParams(this.id);

  @override
  List<Object?> get props => [id];
}
