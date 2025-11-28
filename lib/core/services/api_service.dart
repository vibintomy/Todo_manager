// lib/api/api_service.dart
import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import 'package:json_annotation/json_annotation.dart';

part 'api_service.g.dart';

@RestApi(baseUrl: "http://192.168.31.229:2000/api")
abstract class ApiService {
  factory ApiService(Dio dio, {String? baseUrl}) = _ApiService;

  // ──────────────────────────────────────────────────────────────
  // Auth
  // ──────────────────────────────────────────────────────────────
  @POST("/login")
  Future<AuthResponse> login(@Body() Map<String, dynamic> body);

  @POST("/signup")
  Future<AuthResponse> signup(@Body() Map<String, dynamic> body);

  // ──────────────────────────────────────────────────────────────
  // Todo CRUD – token is auto-injected via ApiClient interceptor
  // ──────────────────────────────────────────────────────────────
  @POST("/add_todo")
  Future<TodoItem> addTodo(@Body() CreateTodoRequest request);

  @GET("/get_todos")
  Future<TodoListResponse> getTodos();

  @PUT("/update_todo/{id}")
  Future<TodoItem> updateTodo(
    @Path("id") String id,
    @Body() UpdateTodoRequest request,
  );

  @DELETE("/delete_todo/{id}")
  Future<void> deleteTodo(@Path("id") String id);
}

// =====================================================================
// Models (all @JsonSerializable)
// =====================================================================

@JsonSerializable()
class AuthResponse {
  final String token;
  final Map<String, dynamic> user;

  AuthResponse({required this.token, required this.user});

  factory AuthResponse.fromJson(Map<String, dynamic> json) =>
      _$AuthResponseFromJson(json);
  Map<String, dynamic> toJson() => _$AuthResponseToJson(this);
}

@JsonSerializable()
class TodoItem {
  @JsonKey(name: '_id')
  final String id;
  final String title;
  final String description;
  final bool completed;
  final String priority;
  final String category;
  final String? dueDate;

  TodoItem({
    required this.id,
    required this.title,
    required this.description,
    required this.completed,
    required this.priority,
    required this.category,
    this.dueDate,
  });

  factory TodoItem.fromJson(Map<String, dynamic> json) =>
      _$TodoItemFromJson(json);
  Map<String, dynamic> toJson() => _$TodoItemToJson(this);
}

@JsonSerializable()
class TodoListResponse {
  final List<TodoItem> todoList;

  TodoListResponse({required this.todoList});

  factory TodoListResponse.fromJson(Map<String, dynamic> json) =>
      _$TodoListResponseFromJson(json);
  Map<String, dynamic> toJson() => _$TodoListResponseToJson(this);
}

@JsonSerializable()
class CreateTodoRequest {
  final String title;
  final String description;
  final String priority;
  final String category;
  final String? dueDate;

  CreateTodoRequest({
    required this.title,
    required this.description,
    required this.priority,
    required this.category,
    this.dueDate,
  });

  factory CreateTodoRequest.fromJson(Map<String, dynamic> json) =>
      _$CreateTodoRequestFromJson(json);
  Map<String, dynamic> toJson() => _$CreateTodoRequestToJson(this);
}

@JsonSerializable()
class UpdateTodoRequest {
  final String title;
  final String description;
  final String priority;
  final String category;
  final bool completed;
  final String? dueDate;

  UpdateTodoRequest({
    required this.title,
    required this.description,
    required this.priority,
    required this.category,
    required this.completed,
    this.dueDate,
  });

  factory UpdateTodoRequest.fromJson(Map<String, dynamic> json) =>
      _$UpdateTodoRequestFromJson(json);
  Map<String, dynamic> toJson() => _$UpdateTodoRequestToJson(this);
}