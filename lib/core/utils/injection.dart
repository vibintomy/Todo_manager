// injection_container.dart
import 'package:get_it/get_it.dart';
import 'package:task_manager/core/services/api_client.dart';
import 'package:task_manager/features/home/data/datasources/todo_remote_datasource.dart';
import 'package:task_manager/features/home/data/repositories/todo_repository_impl.dart';
import 'package:task_manager/features/home/domain/repository/todo_repository.dart';
import 'package:task_manager/features/home/domain/usecases/add_todo_usecases.dart';
import 'package:task_manager/features/home/domain/usecases/delete_todo_usecases.dart';
import 'package:task_manager/features/home/domain/usecases/get_todo_usecases.dart';
import 'package:task_manager/features/home/domain/usecases/update_todo_usecases.dart';

final sl = GetIt.instance;

Future<void> setupLocator() async {
  // ApiClient (Dio + Retrofit) - used elsewhere (auth, etc.)
  sl.registerLazySingleton<ApiClient>(() => ApiClient());

  // TodoRemoteDatasource - no dependencies needed!
  sl.registerLazySingleton<TodoRemoteDatasource>(
    () => TodoRemoteDatasource(),
  );

  // Repository
  sl.registerLazySingleton<TodoRepository>(
    () => TodoRepositoryImpl(remoteDatasource: sl<TodoRemoteDatasource>()),
  );

  // Use cases
  sl.registerLazySingleton(() => GetTodosUsecase(sl<TodoRepository>()));
  sl.registerLazySingleton(() => AddTodoUsecase(sl<TodoRepository>()));
  sl.registerLazySingleton(() => UpdateTodoUsecase(sl<TodoRepository>()));
  sl.registerLazySingleton(() => DeleteTodoUsecase(sl<TodoRepository>()));
}