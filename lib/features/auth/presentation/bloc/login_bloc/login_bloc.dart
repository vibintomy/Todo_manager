
import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:task_manager/features/auth/domain/usecases/login_usecases.dart';
import 'package:task_manager/features/auth/domain/usecases/signup_usecases.dart';
import 'package:task_manager/features/auth/presentation/bloc/login_bloc/login_event.dart';
import 'package:task_manager/features/auth/presentation/bloc/login_bloc/login_state.dart';
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final String baseUrl = "http://192.168.31.229:2000/api";

  AuthBloc() : super(AuthInitial()) {
    on<LoginRequested>(_onLoginRequested);
    on<SignupRequested>(_onSignupRequested);
    on<LogoutRequested>(_onLogoutRequested);
  }

  Future<void> _onLoginRequested(
    LoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());

    try {
      final response = await http.post(
        Uri.parse("$baseUrl/login"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "email": event.email,
          "password": event.password,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final token = data["token"];

        if (token == null) {
          emit(const AuthError(message: "Invalid token received"));
          return;
        }

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString("auth_token", token);

        emit(const AuthSuccess(message: "Login successful"));
      } else {
        emit(AuthError(message: data["error"] ?? "Login failed"));
      }
    } catch (e) {
      emit(AuthError(message: "Error: ${e.toString()}"));
    }
  }

  Future<void> _onSignupRequested(
    SignupRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());

    try {
      final response = await http.post(
        Uri.parse("$baseUrl/signup"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "username": event.name,
          "email": event.email,
          "password": event.password,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final token = data["token"];

        if (token == null) {
          emit(const AuthError(message: "Invalid token received"));
          return;
        }

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString("auth_token", token);

        emit(const AuthSuccess(message: "Account created successfully!"));
      } else {
        emit(AuthError(message: data["error"] ?? "Signup failed"));
      }
    } catch (e) {
      emit(AuthError(message: "Error: ${e.toString()}"));
    }
  }

  Future<void> _onLogoutRequested(
    LogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove("auth_token");
    emit(AuthInitial());
  }
}