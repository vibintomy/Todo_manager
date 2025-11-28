// lib/features/home/data/repositories/todo_repository_impl.dart

import 'package:task_manager/features/home/data/datasources/todo_remote_datasource.dart';
import 'package:task_manager/features/home/data/models/todo_models.dart'; // Correct request models
import 'package:task_manager/features/home/domain/entities/todo_entity.dart';
import 'package:task_manager/features/home/domain/repository/todo_repository.dart';

class TodoRepositoryImpl implements TodoRepository {
  final TodoRemoteDatasource remoteDatasource;

  TodoRepositoryImpl({required this.remoteDatasource});

  @override
  Future<List<TodoEntity>> getTodos() async {
    final models = await remoteDatasource.getTodos();
    return models.map((model) => _modelToEntity(model)).toList();
  }

  @override
  Future<TodoEntity> addTodo(CreateTodoRequest request) async {
    final model = await remoteDatasource.addTodo(request);
    return _modelToEntity(model);
  }

  @override
  Future<TodoEntity> updateTodo(String id, UpdateTodoRequest request) async {
    final model = await remoteDatasource.updateTodo(id, request);
    return _modelToEntity(model);
  }

  @override
  Future<void> deleteTodo(String id) async {
    await remoteDatasource.deleteTodo(id);
  }

  // Helper: Convert TodoModel to TodoEntity
  TodoEntity _modelToEntity(TodoModel model) {
    return TodoEntity(
      id: model.id,
      title: model.title,
      description: model.description,
      completed: model.completed,
      priority: model.priority,
      category: model.category,
      dueDate: model.dueDate,
    );
  }
}