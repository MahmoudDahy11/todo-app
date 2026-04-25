import 'package:dartz/dartz.dart';
import 'package:todo_app/core/error/failures.dart';
import 'package:todo_app/core/usecases/usecase.dart';
import 'package:todo_app/features/todo/domain/repositories/todo_repository.dart';

class DeleteCompletedTodos extends UseCase<Unit, NoParams> {
  final TodoRepository repository;

  DeleteCompletedTodos(this.repository);

  @override
  Future<Either<Failure, Unit>> call(NoParams params) {
    return repository.deleteCompletedTodos();
  }
}
