import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:task_manager/features/auth/presentation/pages/auth_page.dart';
import 'package:task_manager/core/services/api_client.dart';
import 'package:task_manager/core/utils/injection.dart';
import 'package:task_manager/features/auth/presentation/bloc/login_bloc/login_bloc.dart';
import 'package:task_manager/features/home/domain/usecases/add_todo_usecases.dart';
import 'package:task_manager/features/home/domain/usecases/delete_todo_usecases.dart';
import 'package:task_manager/features/home/domain/usecases/get_todo_usecases.dart';
import 'package:task_manager/features/home/domain/usecases/update_todo_usecases.dart';
import 'package:task_manager/core/themes/theme_provider.dart';
import 'package:task_manager/features/home/presentation/bloc/todo_bloc.dart'; // Import TodoBloc
import 'package:task_manager/features/home/presentation/bloc/todo_event.dart';
import 'package:task_manager/splashscreen.dart';
import 'package:task_manager/features/home/presentation/pages/todo_list_page.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize API Client
  await ApiClient().init();

  // Initialize dependencies (get_it, hive, etc.)
  await setupLocator(); // This function sets up get_it or your DI

  runApp(
   ChangeNotifierProvider(create: (context) => ThemeProvider(), child: TodoApp()),
  );
}
class TodoApp extends StatelessWidget {
  const TodoApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(
          create: (context) => AuthBloc(),
        ),

        BlocProvider<TodoBloc>(
          create: (context) => TodoBloc(
            getTodosUsecase: sl<GetTodosUsecase>(),
            addTodoUsecase: sl<AddTodoUsecase>(),
            updateTodoUsecase: sl<UpdateTodoUsecase>(),
            deleteTodoUsecase: sl<DeleteTodoUsecase>(),
          )..add(LoadTodos()),
        ),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, _) {
          return MaterialApp(
            title: 'Todo App',
            debugShowCheckedModeBanner: false,

            // ★ Add Light + Dark theme + switching
            theme: ThemeData.light(),
            darkTheme: ThemeData.dark(),
            themeMode:
                themeProvider.isDarkMode ? ThemeMode.dark : ThemeMode.light,

            initialRoute: '/',
            routes: {
              '/': (context) => const Splashscreen(),
              '/home': (context) => TodoListPage(),
              '/auth': (context) => AuthPage(),
            },
          );
        },
      ),
    );
  }
}
