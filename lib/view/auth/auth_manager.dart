import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:visamanager/view/auth/login_screen.dart';
import 'package:visamanager/view/homescreen.dart';
import 'package:visamanager/viewmodels/auth_viewmodel.dart';

class AuthManager extends StatelessWidget {
  const AuthManager({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();

    if (auth.user == null) {
      return const LoginScreen();
    } else {
      return const Homescreen();
    }
  }
}
