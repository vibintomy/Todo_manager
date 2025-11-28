// features/home/data/datasources/todo_remote_datasource.dart

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:task_manager/features/home/data/models/todo_models.dart';


class TodoRemoteDatasource {
  final String baseUrl = "http://192.168.31.229:2000/api";

  TodoRemoteDatasource();

  // Private method to get token from SharedPreferences (same logic as ApiClient)
  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  // Build headers with token if available
  Future<Map<String, String>> get _headers async {
    final token = await _getToken();
    return {
      "Content-Type": "application/json",
      if (token != null && token.isNotEmpty)
        "Authorization": "Bearer $token",
    };
  }

  Future<List<TodoModel>> getTodos() async {
    try {
      final headers = await _headers;
      final response = await http.get(
        Uri.parse("$baseUrl/get_todos"),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<dynamic> todosJson = data['todoList'] ?? [];
        return todosJson.map((json) => TodoModel.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load todos: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching todos: $e');
    }
  }

  Future<TodoModel> addTodo(CreateTodoRequest request) async {
    try {
      final headers = await _headers;
      final response = await http.post(
        Uri.parse("$baseUrl/add_todo"),
        headers: headers,
        body: jsonEncode(request.toJson()),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return TodoModel.fromJson(data);
      } else {
        throw Exception('Failed to add todo: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error adding todo: $e');
    }
  }

  Future<TodoModel> updateTodo(String id, UpdateTodoRequest request) async {
    try {
      final headers = await _headers;
      final response = await http.put(
        Uri.parse("$baseUrl/update_todo/$id"),
        headers: headers,
        body: jsonEncode(request.toJson()),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return TodoModel.fromJson(data);
      } else {
        throw Exception('Failed to update todo: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error updating todo: $e');
    }
  }

  Future<void> deleteTodo(String id) async {
    try {
      final headers = await _headers;
      final response = await http.delete(
        Uri.parse("$baseUrl/delete_todo/$id"),
        headers: headers,
      );

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception('Failed to delete todo: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error deleting todo: $e');
    }
  }
}