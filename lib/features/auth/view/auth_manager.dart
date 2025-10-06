import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:visamanager/features/auth/view/login_screen.dart';
import 'package:visamanager/features/home/view/homescreen.dart';
import 'package:visamanager/features/auth/viewmodel/auth_viewmodel.dart';

class AuthManager extends StatelessWidget {
  const AuthManager({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();

    if (auth.isAuthenticated) {
      return const Homescreen();
    } else {
      return const LoginScreen();
    }
  }
}
