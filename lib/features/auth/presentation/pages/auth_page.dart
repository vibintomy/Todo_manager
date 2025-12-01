import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:task_manager/core/widgets/custom_form_field.dart';
import 'package:task_manager/core/widgets/custom_text.dart';
import 'package:task_manager/features/auth/presentation/bloc/login_bloc/login_bloc.dart';
import 'package:task_manager/features/auth/presentation/bloc/login_bloc/login_event.dart';
import 'package:task_manager/features/auth/presentation/bloc/login_bloc/login_state.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({Key? key}) : super(key: key);

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  bool isLogin = true;
  bool _obscurePassword = true;

  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final usernameController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  void _handleSubmit(BuildContext context) {
    if (!_formKey.currentState!.validate()) return;

    if (isLogin) {
      context.read<AuthBloc>().add(
            LoginRequested(
              email: emailController.text.trim(),
              password: passwordController.text.trim(),
            ),
          );
    } else {
      context.read<AuthBloc>().add(
            SignupRequested(
              name: usernameController.text.trim(),
              email: emailController.text.trim(),
              password: passwordController.text.trim(),
            ),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BlocConsumer<AuthBloc, AuthState>(
          listener: (context, state) {
            if (state is AuthError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: CustomText(text: state.message, color: Colors.white),
                  backgroundColor: Colors.red,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              );
            } else if (state is AuthSuccess) {
              SharedPreferences.getInstance().then((prefs) {
                    prefs.setBool('isLoggedIn', true);
                  });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: CustomText(text: state.message, color: Colors.white),
                  backgroundColor: Colors.green,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              );
              Navigator.pushReplacementNamed(context, '/home');
            }
          },
          builder: (context, state) {
            final isLoading = state is AuthLoading;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                   

                    // Icon

                    isLogin?SizedBox(
                      height: 200,
                      width: 200,
                      child: Image.asset("assets/icons/app-development.png")):
                    Icon(
                      Icons.person_add_outlined,
                      size: 80,
                      color: Theme.of(context).primaryColor,
                    ),
                    const SizedBox(height: 10),

                    // Title
                    CustomText(
                      text: isLogin ? "Login to your Account" : "Create an Account",
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),

                    // Subtitle
                    CustomText(
                      text: isLogin ? "Login to your account" : "Sign up to get started",
                      fontSize: 16,
                      color: Colors.grey[600],
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 48),

                    // Username Field (only for signup)
                    if (!isLogin) ...[
                      CustomTextField(
                        label: "Full Name",
                        controller: usernameController,
                        prefixIcon: const Icon(Icons.person_outlined),
                        validator: (value) {
                          if (value == null || value.isEmpty) return 'Please enter your name';
                          if (value.length < 2) return 'Name must be at least 2 characters';
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Email Field
                    CustomTextField(
                      label: "Email",
                      controller: emailController,
                      keyboardType: TextInputType.emailAddress,
                      prefixIcon: const Icon(Icons.email_outlined),
                      validator: (value) {
                        if (value == null || value.isEmpty) return 'Please enter your email';
                        if (!value.contains('@') || !value.contains('.')) return 'Please enter a valid email';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Password Field
                    CustomTextField(
                      label: "Password",
                      controller: passwordController,
                      obscureText: _obscurePassword,
                      prefixIcon: const Icon(Icons.lock_outlined),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                        ),
                        onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) return 'Please enter your password';
                        if (value.length < 6) return 'Password must be at least 6 characters';
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),

                    // Submit Button
                    ElevatedButton(
                      onPressed: isLoading ? null : () => _handleSubmit(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        elevation: 2,
                      ),
                      child: isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : CustomText(
                              text: isLogin ? "Login" : "Sign Up",
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                    ),
                    const SizedBox(height: 16),

                    // Toggle Login/Signup
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CustomText(
                          text: isLogin ? "Don't have an account? " : "Already have an account? ",
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                        TextButton(
                          onPressed: isLoading
                              ? null
                              : () {
                                  setState(() {
                                    isLogin = !isLogin;
                                    _formKey.currentState?.reset();
                                    emailController.clear();
                                    passwordController.clear();
                                    usernameController.clear();
                                  });
                                },
                          child: CustomText(
                            text: isLogin ? "Sign Up" : "Login",
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Theme.of(context).primaryColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    usernameController.dispose();
    super.dispose();
  }
}