class TodoModel {
  final String id;
  final String title;
  final String description;
  final bool completed;
  final String priority;
  final String category;
  final String? dueDate;

  TodoModel({
    required this.id,
    required this.title,
    required this.description,
    required this.completed,
    required this.priority,
    required this.category,
    this.dueDate,
  });

  factory TodoModel.fromJson(Map<String, dynamic> json) {
    return TodoModel(
      id: json['_id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      completed: json['completed'] ?? false,
      priority: json['priority'] ?? 'low',
      category: json['category'] ?? '',
      dueDate: json['createdAt'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'title': title,
      'description': description,
      'completed': completed,
      'priority': priority,
      'category': category,
      if (dueDate != null) 'dueDate': dueDate,
    };
  }
}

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

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'priority': priority,
      'category': category,
      if (dueDate != null) 'dueDate': dueDate,
    };
  }
}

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

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'priority': priority,
      'category': category,
      'completed': completed,
      if (dueDate != null) 'dueDate': dueDate,
    };
  }
}


class TodoListResponse {
  final List<TodoModel> todoList;

  TodoListResponse({required this.todoList});

  factory TodoListResponse.fromJson(Map<String, dynamic> json) {
    var list = json['todoList'] as List<dynamic>? ?? [];
    return TodoListResponse(
      todoList: list.map((i) => TodoModel.fromJson(i as Map<String, dynamic>)).toList(),
    );
  }
}

class TodoResponse {
  final TodoModel todo;

  TodoResponse({required this.todo});

  factory TodoResponse.fromJson(Map<String, dynamic> json) {
    return TodoResponse(todo: TodoModel.fromJson(json['todo'] ?? json));
  }
}