// lib/features/home/presentation/pages/todo_list_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task_manager/add_todo_page.dart';
import 'package:task_manager/edit_todo_page.dart';
import 'package:task_manager/features/home/presentation/bloc/todo_bloc.dart';
import 'package:task_manager/features/home/presentation/bloc/todo_event.dart';
import 'package:task_manager/features/home/presentation/bloc/todo_state.dart';

class TodoListPage extends StatelessWidget {
  const TodoListPage({super.key});

  Color _getPriorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'high':
        return Colors.red.shade100;
      case 'medium':
        return Colors.orange.shade100;
      default:
        return Colors.green.shade100;
    }
  }

  @override
  Widget build(BuildContext context) {
    // No BlocProvider here anymore — it's already provided in main.dart
    return Scaffold(
     
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.blueAccent,
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddTodoPage()),
        ),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: BlocBuilder<TodoBloc, TodoState>(
        builder: (context, state) {
          if (state is TodoLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is TodoLoaded) {
            final todos = state.todos;

            if (todos.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.task_alt, size: 80, color: Colors.grey[400]),
                    const SizedBox(height: 16),
                    Text(
                      "No tasks yet!",
                      style: TextStyle(fontSize: 20, color: Colors.grey[600]),
                    ),
                    const Text("Tap + to create your first task"),
                  ],
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: todos.length,
              itemBuilder: (context, index) {
                final todo = todos[index];
                return Dismissible(
                  key: Key(todo.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  onDismissed: (_) {
                    context.read<TodoBloc>().add(DeleteTodoEvent(todo.id));
                  },
                  child: Card(
                    elevation: 4,
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: ListTile(
                      leading: Checkbox(
                        value: todo.completed,
                        activeColor: Colors.blueAccent,
                        onChanged: (_) {
                          context.read<TodoBloc>().add(ToggleTodoCompleteEvent(
                            id: todo.id,
                            completed: !todo.completed,
                          ));
                        },
                      ),
                      title: Text(
                        todo.title,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          decoration: todo.completed ? TextDecoration.lineThrough : null,
                          color: todo.completed ? Colors.grey : null,
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (todo.description.isNotEmpty)
                            Text(todo.description, maxLines: 2, overflow: TextOverflow.ellipsis),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            children: [
                              Chip(
                                label: Text(todo.priority.toUpperCase(), style: const TextStyle(fontSize: 12)),
                                backgroundColor: _getPriorityColor(todo.priority),
                              ),
                              Chip(
                                label: Text(todo.category.capitalize()),
                                backgroundColor: Colors.blue.shade100,
                              ),
                              if (todo.dueDate != null)
                                Chip(
                                  label: Text(todo.dueDate!.split('T')[0]),
                                  backgroundColor: Colors.purple.shade100,
                                ),
                            ],
                          ),
                        ],
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => EditTodoPage(todo: todo)),
                        );
                      },
                    ),
                  ),
                );
              },
            );
          }

          if (state is TodoError) {
            return Center(child: Text("Error: ${state.message}"));
          }

          return const Center(child: Text("Something went wrong"));
        },
      ),
    );
  }
}

extension on String {
  String capitalize() {
    if (isEmpty) return this;
    return this[0].toUpperCase() + substring(1);
  }
}