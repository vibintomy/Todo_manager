class TodoEntity {
  final String id;
  final String title;
  final String description;
  final bool completed;
  final String priority;
  final String category;
  final String? dueDate;

  TodoEntity({
    required this.id,
    required this.title,
    required this.description,
    required this.completed,
    required this.priority,
    required this.category,
    this.dueDate,
  });
}