import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:todo_app/core/error/failures.dart';
import 'package:todo_app/core/usecases/usecase.dart';
import 'package:todo_app/features/todo/domain/entities/todo_entity.dart';
import 'package:todo_app/features/todo/domain/repositories/todo_repository.dart';

class GetTodoById extends UseCase<TodoEntity, GetTodoByIdParams> {
  final TodoRepository repository;

  GetTodoById(this.repository);

  @override
  Future<Either<Failure, TodoEntity>> call(GetTodoByIdParams params) {
    return repository.getTodoById(params.id);
  }
}

class GetTodoByIdParams extends Equatable {
  final String id;

  const GetTodoByIdParams(this.id);

  @override
  List<Object?> get props => [id];
}
