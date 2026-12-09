import 'package:flutter/material.dart';
import 'login_screen.dart';
import 'register_screen.dart';

/// Adapter wrapper for backward compatibility.
/// Directly delegates to [LoginScreen] or [RegisterScreen].
class AuthScreen extends StatelessWidget {
  final bool initialIsRegister;

  const AuthScreen({super.key, this.initialIsRegister = false});

  @override
  Widget build(BuildContext context) {
    return initialIsRegister ? const RegisterScreen() : const LoginScreen();
  }
}
