
import 'package:task_manager/features/home/data/models/todo_models.dart';
import 'package:task_manager/features/home/domain/entities/todo_entity.dart';
import 'package:task_manager/features/home/domain/repository/todo_repository.dart';

class AddTodoUsecase {
  final TodoRepository repository;

  AddTodoUsecase(this.repository);

  Future<TodoEntity> execute(CreateTodoRequest request) async {
    if (request.title.isEmpty) {
      throw Exception('Title cannot be empty');
    }
    return await repository.addTodo(request);
  }
}