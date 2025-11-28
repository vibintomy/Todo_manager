import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task_manager/auth_page.dart';
import 'package:task_manager/core/services/api_client.dart';
import 'package:task_manager/core/utils/injection.dart';
import 'package:task_manager/features/auth/presentation/bloc/login_bloc/login_bloc.dart';
import 'package:task_manager/features/home/domain/usecases/add_todo_usecases.dart';
import 'package:task_manager/features/home/domain/usecases/delete_todo_usecases.dart';
import 'package:task_manager/features/home/domain/usecases/get_todo_usecases.dart';
import 'package:task_manager/features/home/domain/usecases/update_todo_usecases.dart';
import 'package:task_manager/features/home/presentation/bloc/todo_bloc.dart'; // Import TodoBloc
import 'package:task_manager/features/home/presentation/bloc/todo_event.dart';
import 'package:task_manager/todo_list_page.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize API Client
  await ApiClient().init();

  // Initialize dependencies (get_it, hive, etc.)
  await setupLocator(); // This function sets up get_it or your DI

  runApp(const TodoApp());
}

class TodoApp extends StatelessWidget {
  const TodoApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        // Auth Bloc (assuming it's parameterless or already registered)
        BlocProvider<AuthBloc>(
          create: (context) => AuthBloc(),
        ),

        // Todo Bloc with injected use cases via get_it (recommended)
        BlocProvider<TodoBloc>(
          create: (context) => TodoBloc(
            getTodosUsecase: sl<GetTodosUsecase>(),
            addTodoUsecase: sl<AddTodoUsecase>(),
            updateTodoUsecase: sl<UpdateTodoUsecase>(),
            deleteTodoUsecase: sl<DeleteTodoUsecase>(),
          )..add(LoadTodos()), // Optional: load todos on app start
        ),
      ],
      child: MaterialApp(
        title: 'Todo App',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.blue,
          inputDecorationTheme: InputDecorationTheme(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        initialRoute: '/',
        routes: {
          '/': (context) => const AuthPage(),
          '/home': (context) => TodoListPage(),
        },
      ),
    );
  }
}