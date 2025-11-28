import 'package:equatable/equatable.dart';

abstract class TodoEvent extends Equatable {
  const TodoEvent();

  @override
  List<Object?> get props => [];
}

class LoadTodos extends TodoEvent {}

class AddTodoEvent extends TodoEvent {
  final String title;
  final String description;
  final String priority;
  final String category;
  final String? dueDate;

  const AddTodoEvent({
    required this.title,
    required this.description,
    required this.priority,
    required this.category,
    this.dueDate,
  });

  @override
  List<Object?> get props => [title, description, priority, category, dueDate];
}

class UpdateTodoEvent extends TodoEvent {
  final String id;
  final String title;
  final String description;
  final String priority;
  final String category;
  final bool completed;
  final String? dueDate;

  const UpdateTodoEvent({
    required this.id,
    required this.title,
    required this.description,
    required this.priority,
    required this.category,
    required this.completed,
    this.dueDate,
  });

  @override
  List<Object?> get props => [id, title, description, priority, category, completed, dueDate];
}

class DeleteTodoEvent extends TodoEvent {
  final String id;

  const DeleteTodoEvent(this.id);

  @override
  List<Object?> get props => [id];
}

class ToggleTodoCompleteEvent extends TodoEvent {
  final String id;
  final bool completed;

  const ToggleTodoCompleteEvent({required this.id, required this.completed});

  @override
  List<Object?> get props => [id, completed];
}