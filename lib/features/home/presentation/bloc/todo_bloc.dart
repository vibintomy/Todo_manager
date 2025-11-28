import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task_manager/features/home/data/models/todo_models.dart';
import 'package:task_manager/features/home/domain/entities/todo_entity.dart';
import 'package:task_manager/features/home/domain/usecases/add_todo_usecases.dart';
import 'package:task_manager/features/home/domain/usecases/delete_todo_usecases.dart';
import 'package:task_manager/features/home/domain/usecases/get_todo_usecases.dart';
import 'package:task_manager/features/home/domain/usecases/update_todo_usecases.dart';
import 'package:task_manager/features/home/presentation/bloc/todo_event.dart';
import 'package:task_manager/features/home/presentation/bloc/todo_state.dart';

class TodoBloc extends Bloc<TodoEvent, TodoState> {
  final GetTodosUsecase getTodosUsecase;
  final AddTodoUsecase addTodoUsecase;
  final UpdateTodoUsecase updateTodoUsecase;
  final DeleteTodoUsecase deleteTodoUsecase;

  List<TodoEntity> _cachedTodos = [];

  TodoBloc({
    required this.getTodosUsecase,
    required this.addTodoUsecase,
    required this.updateTodoUsecase,
    required this.deleteTodoUsecase,
  }) : super(TodoInitial()) {
    on<LoadTodos>(_onLoadTodos);
    on<AddTodoEvent>(_onAddTodo);
    on<UpdateTodoEvent>(_onUpdateTodo);
    on<DeleteTodoEvent>(_onDeleteTodo);
    on<ToggleTodoCompleteEvent>(_onToggleTodoComplete);
  }

  Future<void> _onLoadTodos(LoadTodos event, Emitter<TodoState> emit) async {
    emit(TodoLoading());

    try {
      _cachedTodos = await getTodosUsecase.execute();
      emit(TodoLoaded(todos: _cachedTodos));
    } catch (e) {
      emit(TodoError(message: e.toString()));
    }
  }

  Future<void> _onAddTodo(AddTodoEvent event, Emitter<TodoState> emit) async {
    try {
      final request = CreateTodoRequest(
        title: event.title,
        description: event.description,
        priority: event.priority,
        category: event.category,
        dueDate: event.dueDate,
      );

      final newTodo = await addTodoUsecase.execute(request);
      _cachedTodos.insert(0, newTodo);
      
      emit(TodoOperationSuccess(
        message: 'Todo added successfully',
        todos: _cachedTodos,
      ));
      emit(TodoLoaded(todos: _cachedTodos));
    } catch (e) {
      emit(TodoError(message: e.toString()));
      emit(TodoLoaded(todos: _cachedTodos));
    }
  }

  Future<void> _onUpdateTodo(UpdateTodoEvent event, Emitter<TodoState> emit) async {
    final previousTodos = List<TodoEntity>.from(_cachedTodos);

    try {
      final request = UpdateTodoRequest(
        title: event.title,
        description: event.description,
        priority: event.priority,
        category: event.category,
        completed: event.completed,
        dueDate: event.dueDate,
      );

      final updatedTodo = await updateTodoUsecase.execute(event.id, request);
      
      final index = _cachedTodos.indexWhere((todo) => todo.id == event.id);
      if (index != -1) {
        _cachedTodos[index] = updatedTodo;
      }

      emit(TodoOperationSuccess(
        message: 'Todo updated successfully',
        todos: _cachedTodos,
      ));
      emit(TodoLoaded(todos: _cachedTodos));
    } catch (e) {
      _cachedTodos = previousTodos;
      emit(TodoError(message: e.toString()));
      emit(TodoLoaded(todos: _cachedTodos));
    }
  }

  Future<void> _onDeleteTodo(DeleteTodoEvent event, Emitter<TodoState> emit) async {
    final previousTodos = List<TodoEntity>.from(_cachedTodos);
    
    // Optimistic update
    _cachedTodos.removeWhere((todo) => todo.id == event.id);
    emit(TodoLoaded(todos: _cachedTodos));

    try {
      await deleteTodoUsecase.execute(event.id);
      
      emit(TodoOperationSuccess(
        message: 'Todo deleted successfully',
        todos: _cachedTodos,
      ));
      emit(TodoLoaded(todos: _cachedTodos));
    } catch (e) {
      _cachedTodos = previousTodos;
      emit(TodoError(message: e.toString()));
      emit(TodoLoaded(todos: _cachedTodos));
    }
  }

  Future<void> _onToggleTodoComplete(
    ToggleTodoCompleteEvent event,
    Emitter<TodoState> emit,
  ) async {
    final previousTodos = List<TodoEntity>.from(_cachedTodos);
    
    // Optimistic update
    final index = _cachedTodos.indexWhere((todo) => todo.id == event.id);
    if (index != -1) {
      final todo = _cachedTodos[index];
      _cachedTodos[index] = TodoEntity(
        id: todo.id,
        title: todo.title,
        description: todo.description,
        completed: event.completed,
        priority: todo.priority,
        category: todo.category,
        dueDate: todo.dueDate,
      );
      emit(TodoLoaded(todos: _cachedTodos));
    }

    try {
      final todo = previousTodos.firstWhere((t) => t.id == event.id);
      final request = UpdateTodoRequest(
        title: todo.title,
        description: todo.description,
        priority: todo.priority,
        category: todo.category,
        completed: event.completed,
        dueDate: todo.dueDate,
      );

      await updateTodoUsecase.execute(event.id, request);
    } catch (e) {
      _cachedTodos = previousTodos;
      emit(TodoLoaded(todos: _cachedTodos));
    }
  }
}