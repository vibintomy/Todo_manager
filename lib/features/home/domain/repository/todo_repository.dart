// lib/features/home/domain/repository/todo_repository.dart

import 'package:task_manager/features/home/data/models/todo_models.dart'; // This is the key!
import 'package:task_manager/features/home/domain/entities/todo_entity.dart';

abstract class TodoRepository {
  Future<List<TodoEntity>> getTodos();
  Future<TodoEntity> addTodo(CreateTodoRequest request);
  Future<TodoEntity> updateTodo(String id, UpdateTodoRequest request);
  Future<void> deleteTodo(String id);
}