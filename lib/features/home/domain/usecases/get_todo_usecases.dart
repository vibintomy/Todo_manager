import 'package:task_manager/features/home/domain/entities/todo_entity.dart';
import 'package:task_manager/features/home/domain/repository/todo_repository.dart';

class GetTodosUsecase {
  final TodoRepository repository;

  GetTodosUsecase(this.repository);

  Future<List<TodoEntity>> execute() async {
    return await repository.getTodos();
  }
}
