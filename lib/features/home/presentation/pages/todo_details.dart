// lib/todo_details.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:task_manager/core/constants/colors.dart';
import 'package:task_manager/core/widgets/custom_text.dart';
import 'package:task_manager/features/home/domain/entities/todo_entity.dart';
import 'package:task_manager/features/home/presentation/pages/edit_todo_page.dart';

class TodoDetailsPage extends StatelessWidget {
  final TodoEntity todo;

  const TodoDetailsPage({super.key, required this.todo});

  String _formatDueDate(String? isoDate) {
    if (isoDate == null || isoDate.isEmpty) return "No due date";

    final date = DateTime.tryParse(isoDate);
    if (date == null) return "Invalid date";

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final taskDate = DateTime(date.year, date.month, date.day);

    if (taskDate == today) {
      return "Today • ${DateFormat('h:mm a').format(date)}";
    } else if (taskDate == tomorrow) {
      return "Tomorrow • ${DateFormat('h:mm a').format(date)}";
    } else if (taskDate.isBefore(today)) {
      return "Overdue • ${DateFormat('MMM d').format(date)}";
    } else {
      return DateFormat('EEE, MMM d • h:mm a').format(date);
    }
  }

  Color _getPriorityColor(String priority) {
    return switch (priority.toLowerCase()) {
      'high' => Colors.red.shade600,
      'medium' => Colors.orange.shade600,
      'low' => Colors.green.shade600,
      _ => Colors.grey.shade600,
    };
  }

  Color _getCategoryColor(String category) {
    final map = {
      'personal': Colors.pink.shade500,
      'work': Colors.blue.shade600,
      'study': Colors.orange.shade600,
      'health': Colors.green.shade600,
      'other': Colors.purple.shade500,
    };
    return map[category.toLowerCase()] ?? Colors.grey.shade600;
  }

  @override
  Widget build(BuildContext context) {
    final isOverdue =
        todo.dueDate != null &&
        DateTime.tryParse(todo.dueDate!)!.isBefore(DateTime.now()) &&
        !todo.completed;

    return Scaffold(
   
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.black87,
        title: CustomText(
          text: "Task Details",
          color: Theme.of(context).textTheme.bodyLarge!.color,

          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Main Task Card
            Card(
              elevation: 8,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: CustomText(
                            text: todo.title,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Icon(
                          todo.completed
                              ? Icons.check_circle
                              : Icons.radio_button_unchecked,
                          color: todo.completed ? Colors.green : Colors.orange,
                          size: 36,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: todo.completed
                            ? Colors.green.withOpacity(0.15)
                            : isOverdue
                            ? Colors.red.withOpacity(0.15)
                            : Colors.orange.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: CustomText(
                        text: todo.completed
                            ? "Completed"
                            : isOverdue
                            ? "Overdue"
                            : "Pending",
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: todo.completed
                            ? Colors.green.shade700
                            : isOverdue
                            ? Colors.red.shade700
                            : Colors.orange.shade700,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Description
                    if (todo.description?.isNotEmpty == true) ...[
                      CustomText(
                        text: "Description",
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[800],
                      ),
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: CustomText(
                          text: todo.description!,
                          fontSize: 16,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],

                    // Priority & Category
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        Chip(
                          backgroundColor: _getPriorityColor(
                            todo.priority,
                          ).withOpacity(0.15),
                          side: BorderSide(
                            color: _getPriorityColor(
                              todo.priority,
                            ).withOpacity(0.4),
                          ),
                          avatar: Icon(
                            Icons.flag,
                            color: _getPriorityColor(todo.priority),
                            size: 20,
                          ),
                          label: CustomText(
                            text: todo.priority.capitalize(),
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: _getPriorityColor(todo.priority),
                          ),
                        ),
                        if (todo.category.isNotEmpty)
                          Chip(
                            backgroundColor: _getCategoryColor(
                              todo.category,
                            ).withOpacity(0.15),
                            avatar: Icon(
                              Icons.category_outlined,
                              color: _getCategoryColor(todo.category),
                              size: 20,
                            ),
                            label: CustomText(
                              text: todo.category.capitalize(),
                              fontSize: 15,
                              color: _getCategoryColor(todo.category),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 32),

            // Two Info Cards Side by Side - NO OVERFLOW
            Row(
              children: [
                Expanded(
                  child: _infoCard(
                    icon: Icons.calendar_today_rounded,
                    label: "Due Date",
                    value: _formatDueDate(todo.dueDate),
                    color: isOverdue
                        ? Colors.red.shade600
                        : Colors.purple.shade600,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _infoCard(
                    icon: Icons.check_circle_outline,
                    label: "Status",
                    value: todo.completed ? "Completed" : "Pending",
                    color: todo.completed
                        ? Colors.green.shade600
                        : Colors.orange.shade600,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),
            Center(
              child: SizedBox(
                height: 56,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 4,
                  ),
                  child: CustomText(
                    text: "Ok I Understand!",
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      height: 150, // Fixed height - prevents overflow
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 34, color: color),
          const SizedBox(height: 12),
          CustomText(
            text: label,
            fontSize: 13,
            color: Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
          const SizedBox(height: 8),
          CustomText(
            text: value,
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: AppColors.black87,
            textAlign: TextAlign.center,
            maxLines: 2,
          ),
        ],
      ),
    );
  }
}

extension StringX on String {
  String capitalize() {
    if (isEmpty) return this;
    return this[0].toUpperCase() + substring(1).toLowerCase();
  }
}
