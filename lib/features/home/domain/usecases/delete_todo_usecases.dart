import 'package:task_manager/features/home/domain/repository/todo_repository.dart';

class DeleteTodoUsecase {
  final TodoRepository repository;

  DeleteTodoUsecase(this.repository);

  Future<void> execute(String id) async {
    await repository.deleteTodo(id);
  }
}