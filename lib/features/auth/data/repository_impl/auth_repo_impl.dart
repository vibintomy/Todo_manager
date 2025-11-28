import 'package:task_manager/features/auth/data/datasource/auth_remote_datasource.dart';
import 'package:task_manager/features/auth/data/datasource/local_datasource.dart';
import 'package:task_manager/features/auth/domain/repositories/auth_repositories.dart';
class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDatasource remoteDatasource;
  final AuthLocalDatasource localDatasource;

  AuthRepositoryImpl({
    required this.remoteDatasource,
    required this.localDatasource,
  });

  @override
  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await remoteDatasource.login(email, password);
    await localDatasource.saveToken(response.token);
    await localDatasource.saveUserData(response.user);
    return response.user;
  }

  @override
  Future<Map<String, dynamic>> signup(
    String name,
    String email,
    String password,
  ) async {
    final response = await remoteDatasource.signup(name, email, password);
    await localDatasource.saveToken(response.token);
    await localDatasource.saveUserData(response.user);
    return response.user;
  }

  @override
  Future<void> logout() async {
    await localDatasource.clearToken();
  }

  @override
  Future<String?> getStoredToken() async {
    return await localDatasource.getToken();
  }
}