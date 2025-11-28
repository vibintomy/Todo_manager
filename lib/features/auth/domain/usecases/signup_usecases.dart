import 'package:task_manager/features/auth/domain/repositories/auth_repositories.dart';

class SignupUsecase {
  final AuthRepository repository;

  SignupUsecase(this.repository);

  Future<Map<String, dynamic>> execute(
    String name,
    String email,
    String password,
  ) async {
    // Validation
    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      throw Exception('All fields are required');
    }
    
    if (name.length < 2) {
      throw Exception('Name must be at least 2 characters');
    }
    
    if (!email.contains('@')) {
      throw Exception('Invalid email format');
    }
    
    if (password.length < 6) {
      throw Exception('Password must be at least 6 characters');
    }

    return await repository.signup(name, email, password);
  }
}