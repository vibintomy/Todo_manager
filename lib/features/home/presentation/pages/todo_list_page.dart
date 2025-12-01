// lib/features/home/presentation/pages/todo_list_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:task_manager/features/home/presentation/pages/add_todo_page.dart';
import 'package:task_manager/core/widgets/custom_text.dart';
import 'package:task_manager/features/home/presentation/pages/edit_todo_page.dart';
import 'package:task_manager/features/home/domain/entities/todo_entity.dart';
import 'package:task_manager/features/home/presentation/bloc/todo_bloc.dart';
import 'package:task_manager/features/home/presentation/bloc/todo_event.dart';
import 'package:task_manager/features/home/presentation/bloc/todo_state.dart';
import 'package:task_manager/features/home/presentation/widgets/drawer.dart';
import 'package:task_manager/features/home/presentation/pages/todo_details.dart';


enum TaskFilter {
  all,
  active,
  completed,
}

class TodoListPage extends StatefulWidget {
  const TodoListPage({super.key});

  @override
  State<TodoListPage> createState() => _TodoListPageState();
}

class _TodoListPageState extends State<TodoListPage> {
  TaskFilter _filter = TaskFilter.all;

  final Map<String, Color> _categoryColors = {
    'personal': Colors.pink.shade400,
    'work': Colors.blue.shade600,
    'study': Colors.orange.shade600,
    'health': Colors.green.shade600,
    'other': Colors.grey.shade600,
  };

  Color _getPriorityColor(String priority) {
    return switch (priority.toLowerCase()) {
      'high' => Colors.red.shade500,
      'medium' => Colors.purple.shade500,
      _ => Colors.green.shade500,
    };
  }

  String _formatDate(String isoDate) {
    final date = DateTime.tryParse(isoDate);
    if (date == null) return "";
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final taskDate = DateTime(date.year, date.month, date.day);

    if (taskDate == today) return "Today";
    if (taskDate == tomorrow) return "Tomorrow";
    return "${date.day}/${date.month}";
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        drawer: MainDrawer(),
        floatingActionButton: FloatingActionButton(
          backgroundColor: Colors.blueAccent,
          elevation: 8,
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddTodoPage()),
          ),
          child: const Icon(Icons.add, color: Colors.white, size: 32),
        ),
        body: BlocBuilder<TodoBloc, TodoState>(
          builder: (context, state) {
            if (state is TodoLoading) {
              return const Center(child: CircularProgressIndicator(color: Colors.blueAccent));
            }

            if (state is TodoLoaded) {
              var todos = state.todos;

              final filteredTodos = todos.where((todo) {
                return switch (_filter) {
                  TaskFilter.all => true,
                  TaskFilter.active => !todo.completed,
                  TaskFilter.completed => todo.completed,
                };
              }).toList();
              
              final todayCount = todos.where((t) {
                if (t.dueDate == null) return false;
                final date = DateTime.tryParse(t.dueDate!);
                if (date == null) return false;
                final today = DateTime.now();
                return date.year == today.year && date.month == today.month && date.day == today.day;
              }).length;

              if (todos.isEmpty) {
                return _buildEmptyState();
              }

              return CustomScrollView(
                slivers: [
                  // Header
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CustomText(
                            text: "My Tasks",
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).textTheme.bodyLarge!.color,

                          ),
                          const SizedBox(height: 8),
                          CustomText(
                            text: todayCount > 0
                                ? "$todayCount task${todayCount > 1 ? 's' : ''} due today"
                                : "No tasks due today",
                            fontSize: 16,
                            color: Colors.grey[600],
                          ),
                          const SizedBox(height: 20),

                          // Filter Chips
                          SizedBox(
                            height: 48,
                            child: ListView(
                              scrollDirection: Axis.horizontal,
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              children: [
                                _buildFilterChip("All", TaskFilter.all, Colors.blueAccent),
                                _buildFilterChip("Active", TaskFilter.active, Colors.green),
                                _buildFilterChip("Completed", TaskFilter.completed, Colors.purple),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                       
                        ],
                      ),
                    ),
                  ),

                  // Task List
                  filteredTodos.isEmpty
                      ? SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.all(60),
                            child: Center(
                              child: CustomText(
                                text: "No tasks match this filter",
                                fontSize: 18,
                                color: Colors.grey[600],
                              ),
                            ),
                          ),
                        )
                      : SliverPadding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          sliver: SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                final todo = filteredTodos[index];
                               final date = DateTime.parse(todo.dueDate.toString());
                               final formattedDate = DateFormat('yyyy-MM-dd').format(date);
                                return Dismissible(
                                  key: Key(todo.id),
                                  direction: DismissDirection.endToStart,
                                  background: Container(
                                    margin: const EdgeInsets.symmetric(vertical: 8),
                                    decoration: BoxDecoration(
                                      color: Colors.red,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    alignment: Alignment.centerRight,
                                    padding: const EdgeInsets.only(right: 24),
                                    child: const Icon(Icons.delete_sweep, color: Colors.white, size: 32),
                                  ),
                                  onDismissed: (_) {
                                    context.read<TodoBloc>().add(DeleteTodoEvent(todo.id));
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: CustomText(text: "Task deleted", color: Colors.white),
                                        backgroundColor: Colors.red,
                                        behavior: SnackBarBehavior.floating,
                                      ),
                                    );
                                  },
                                  child: InkWell(
                                    onTap: () {
                                       Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>TodoDetailsPage(todo: todo),
                                  ),
                                );
                                    },
                                    child: Container(
                                      margin: const EdgeInsets.symmetric(vertical: 8),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(color: Colors.grey.shade400, width: 1.2),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withOpacity(0.1),
                                            blurRadius: 10,
                                            offset: const Offset(0, 4),
                                          ),
                                        ],
                                      ),
                                      child: Stack(
                                        children: [
                                          Row(
                                            children: [
                                              // Priority Left Stripe
                                              Container(
                                                width: 6,
                                                decoration: BoxDecoration(
                                                  color: _getPriorityColor(todo.priority),
                                                  borderRadius: const BorderRadius.only(
                                                    topLeft: Radius.circular(12),
                                                    bottomLeft: Radius.circular(12),
                                                  ),
                                                ),
                                              ),
                                              Expanded(
                                                child: Padding(
                                                  padding: const EdgeInsets.all(16),
                                                  child: Column(
                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                    children: [
                                                      CustomText(
                                                        text: todo.title,
                                                        fontSize: 18,
                                                        fontWeight: FontWeight.w600,
                                                        
                                                        
                                                      ),
                                                      const SizedBox(height: 8),
                                                      Wrap(
                                                        spacing: 8,
                                                        children: [
                                                          Chip(
                                                            label: CustomText(
                                                              text: todo.priority,
                                                              fontSize: 12,
                                                              fontWeight: FontWeight.bold,
                                                              color: _getPriorityColor(todo.priority).withOpacity(0.9),
                                                            ),
                                                            backgroundColor: _getPriorityColor(todo.priority).withOpacity(0.1),
                                                            side: BorderSide(color: _getPriorityColor(todo.priority).withOpacity(0.4)),
                                                          ),
                                                          if (todo.category.isNotEmpty)
                                                            Chip(
                                                              label: CustomText(
                                                                text: todo.category,
                                                                fontSize: 12,
                                                                color: _categoryColors[todo.category.toLowerCase()] ?? Colors.grey,
                                                              ),
                                                              backgroundColor: (_categoryColors[todo.category.toLowerCase()] ?? Colors.grey).withOpacity(0.1),
                                                            ),
                                                        ],
                                                      ),
                                                      const SizedBox(height: 12),
                                                      Row(
                                                        children: [
                                                          
                                                          if (todo.dueDate != null) ...[
                                                            Icon(Icons.calendar_today, size: 16, color: Colors.grey[600]),
                                                            const SizedBox(width: 6),
                                                            CustomText(
                                                              text: _formatDate(todo.dueDate!),
                                                              fontSize: 13,
                                                              color: Colors.grey[700],
                                                            ),
                                                       
                                                          ],
                                      
                                                          const SizedBox(width: 12),
                                                          Icon(Icons.checklist, size: 18, color: Colors.grey[600]),
                                                          const SizedBox(width: 12),
                                                          Icon(Icons.person_outline, size: 18, color: Colors.grey[600]),
                                                          SizedBox(width: 50,),
                                                          
                                                          CustomText(text:formattedDate,fontSize: 10, )
                                                          
                                                        ],
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                    
                                          // Three Dots Menu (Top Right)
                                          Positioned(
                                            top: 8,
                                            right: 8,
                                            child: PopupMenuButton<String>(
                                              icon: const Icon(Icons.more_vert, color: Colors.grey, size: 22),
                                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                              offset: const Offset(0, 40),
                                              onSelected: (value) {
                                                switch (value) {
                                                  case 'edit':
                                                    Navigator.push(
                                                      context,
                                                      MaterialPageRoute(builder: (_) => EditTodoPage(todo: todo)),
                                                    );
                                                    break;
                                                  case 'toggle':
                                                    context.read<TodoBloc>().add(ToggleTodoCompleteEvent(
                                                      id: todo.id,
                                                      completed: !todo.completed,
                                                    ));
                                                    setState(() {
                                                      
                                                    });
                                                    break;
                                                  case 'delete':
                                                    context.read<TodoBloc>().add(DeleteTodoEvent(todo.id));
                                                    ScaffoldMessenger.of(context).showSnackBar(
                                                      SnackBar(
                                                        content: CustomText(text: "Task deleted", color: Colors.white),
                                                        backgroundColor: Colors.red,
                                                        behavior: SnackBarBehavior.floating,
                                                      ),
                                                    );
                                                    setState(() {
                                                      
                                                    });
                                                    break;
                                                }
                                              },
                                              itemBuilder: (context) => [
                                                PopupMenuItem(
                                                  value: 'edit',
                                                  child: Row(
                                                    children: [
                                                      Icon(Icons.edit_outlined, size: 20, color: Colors.blueAccent),
                                                      const SizedBox(width: 12),
                                                      CustomText(text: "Edit", fontSize: 14),
                                                    ],
                                                  ),
                                                ),
                                                PopupMenuItem(
                                                  value: 'toggle',
                                                  child: Row(
                                                    children: [
                                                      Icon(
                                                        todo.completed ? Icons.undo : Icons.check_circle_outline,
                                                        size: 20,
                                                        color: todo.completed ? Colors.orange : Colors.green,
                                                      ),
                                                      const SizedBox(width: 12),
                                                      CustomText(
                                                        text: todo.completed ? "Mark as Incomplete" : "Mark as Complete",
                                                        fontSize: 14,
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                PopupMenuItem(
                                                  value: 'delete',
                                                  child: Row(
                                                    children: [
                                                      Icon(Icons.delete_outline, size: 20, color: Colors.red),
                                                      const SizedBox(width: 12),
                                                      CustomText(text: "Delete", fontSize: 14, color: Colors.red),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                              childCount: filteredTodos.length,
                            ),
                          ),
                        ),
                ],
              );
            }

            if (state is TodoError) {
              return _buildErrorState(state.message);
            }

            return const Center(child: CircularProgressIndicator());
          },
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, TaskFilter filter, Color color) {
    final isSelected = _filter == filter;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: ChoiceChip(
        label: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 4),
          child: CustomText(
            text: label,
            fontSize: 14,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected ? Colors.white : color,
          ),
        ),
        selected: isSelected,
        onSelected: (_) => setState(() => _filter = filter),
        selectedColor: color,
        backgroundColor: color.withOpacity(0.12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30),
          side: BorderSide(color: isSelected ? color : Colors.transparent, width: 1.5),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.task_alt, size: 100, color: Colors.grey[400]),
          const SizedBox(height: 24),
          CustomText(text: "No tasks yet!", fontSize: 26, fontWeight: FontWeight.bold, color: Colors.grey[700]),
          const SizedBox(height: 12),
          CustomText(text: "Tap the + button to create your first task", fontSize: 16, color: Colors.grey[600]),
        ],
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 80, color: Colors.red),
          const SizedBox(height: 16),
          CustomText(text: "Oops! Something went wrong", fontSize: 20, fontWeight: FontWeight.bold),
          const SizedBox(height: 8),
          CustomText(text: message, fontSize: 14, color: Colors.grey[600], textAlign: TextAlign.center),
        ],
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