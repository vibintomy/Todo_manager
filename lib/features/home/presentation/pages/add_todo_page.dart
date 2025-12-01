// lib/features/home/presentation/pages/add_todo_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task_manager/core/constants/colors.dart';
import 'package:task_manager/core/widgets/custom_form_field.dart';
import 'package:task_manager/core/widgets/custom_text.dart';
import 'package:task_manager/features/home/presentation/bloc/todo_bloc.dart';
import 'package:task_manager/features/home/presentation/bloc/todo_event.dart';

class AddTodoPage extends StatefulWidget {
  const AddTodoPage({super.key});

  @override
  State<AddTodoPage> createState() => _AddTodoPageState();
}

class _AddTodoPageState extends State<AddTodoPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();

  DateTime? _selectedDate;
  String _priority = "low";
  String _category = "personal";

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppColors.blueAccent,
              onPrimary: AppColors.white,
              surface: AppColors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    context.read<TodoBloc>().add(
      AddTodoEvent(
        title: _titleController.text.trim(),
        description: _descController.text.trim(),
        priority: _priority,
        category: _category,
        dueDate: _selectedDate?.toIso8601String(),
      ),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: AlignmentGeometry.topLeft,
                    child: GestureDetector(
                      onTap: () {
                        Navigator.pop(context);
                      },
                      child: Icon(Icons.arrow_back_ios),
                    ),
                  ),
                  SizedBox(height: 10),

                  CustomText(
                    text: 'Create \nnew task',
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                  ),
                  SizedBox(height: 20),
                  // Title Field
                  CustomTextField(
                    label: "Task Title *",
                    controller: _titleController,
                    prefixIcon: const Icon(
                      Icons.title,
                      color: AppColors.blueAccent,
                    ),
                    keyboardType: TextInputType.text,

                    validator: (value) => value?.trim().isEmpty ?? true
                        ? "Title is required"
                        : null,
                  ),
                  const SizedBox(height: 16),

                  // Description Field
                  CustomTextField(
                    label: "Description (Optional)",
                    controller: _descController,
                    prefixIcon: const Icon(Icons.description_outlined),
                    keyboardType: TextInputType.multiline,
                    maxLines: 5,
                  ),
                  const SizedBox(height: 16),

                  // Priority Dropdown
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors().grey50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color:  AppColors().grey300),
                    ),
                    child: DropdownButtonFormField<String>(
                      value: _priority,
                      decoration: const InputDecoration(
                        labelText: "Priority",
                        prefixIcon: Icon(
                          Icons.flag_outlined,
                          color: AppColors.redAccent,
                        ),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(horizontal: 16),
                      ),
                      items: ["low", "medium", "high"].map((p) {
                        final color = p == "high"
                            ? AppColors.red
                            : p == "medium"
                            ? AppColors.orange
                            : AppColors.green;
                        return DropdownMenuItem(
                          value: p,
                          child: Row(
                            children: [
                              Icon(Icons.circle, size: 12, color: color),
                              const SizedBox(width: 8),
                              CustomText(
                                text: p[0].toUpperCase() + p.substring(1),
                                fontWeight: FontWeight.w500,
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                      onChanged: (v) => setState(() => _priority = v!),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Category Dropdown
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors().grey50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors().grey300),
                    ),
                    child: DropdownButtonFormField<String>(
                      value: _category,
                      decoration: const InputDecoration(
                        labelText: "Category",
                        prefixIcon: Icon(
                          Icons.category_outlined,
                          color: AppColors.purple,
                        ),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(horizontal: 16),
                      ),
                      items: ["personal", "work", "study", "health", "other"]
                          .map(
                            (c) => DropdownMenuItem(
                              value: c,
                              child: CustomText(
                                text: c[0].toUpperCase() + c.substring(1),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (v) => setState(() => _category = v!),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Due Date Picker
                  InkWell(
                    onTap: _pickDate,
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 18,
                        horizontal: 16,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors().grey50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors().grey300),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.calendar_today,
                            color: AppColors.blueAccent,
                          ),
                          const SizedBox(width: 12),
                          CustomText(
                            text: _selectedDate == null
                                ? "Pick Due Date (Optional)"
                                : "${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}",
                            fontSize: 16,
                            color: _selectedDate == null
                                ? Colors.grey[600]
                                : AppColors.black87,
                            fontWeight: _selectedDate == null
                                ? FontWeight.normal
                                : FontWeight.w500,
                          ),
                          const Spacer(),
                          if (_selectedDate != null)
                            IconButton(
                              icon: const Icon(Icons.clear, size: 20),
                              onPressed: () =>
                                  setState(() => _selectedDate = null),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Submit Button
                  SizedBox(
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 4,
                      ),
                      child: CustomText(
                        text: "Add Task",
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }
}
