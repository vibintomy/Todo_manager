import 'package:dio/dio.dart';
import 'package:task_manager/core/services/api_service.dart';

class AuthRemoteDatasource {
  final ApiService apiService;

  AuthRemoteDatasource(this.apiService);

  Future<AuthResponse> login(String email, String password) async {
    try {
      final response = await apiService.login({
        'email': email,
        'password': password,
      });
      return response;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<AuthResponse> signup(String name, String email, String password) async {
    try {
      final response = await apiService.signup({
        'name': name,
        'email': email,
        'password': password,
      });
      return response;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  String _handleError(DioException error) {
    if (error.response != null) {
      final data = error.response?.data;
      if (data is Map && data.containsKey('message')) {
        return data['message'];
      }
      return 'Request failed';
    }
    return 'Network error. Please check your connection.';
  }
}
