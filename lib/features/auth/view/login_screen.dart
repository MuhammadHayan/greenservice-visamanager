import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:visamanager/core/config/app_responsive.dart';
import 'package:visamanager/core/config/app_routes.dart';
import 'package:visamanager/core/widgets/custom_pop_scope.dart';
import 'package:visamanager/core/widgets/custom_snackbar.dart';
import 'package:visamanager/core/widgets/custom_textfield.dart';
import 'package:visamanager/core/widgets/custom_button.dart';
import 'package:visamanager/core/config/app_colors.dart';
import 'package:visamanager/features/auth/viewmodel/auth_viewmodel.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _onLogin(BuildContext context) async {
    final auth = context.read<AuthViewModel>();
    if (!_formKey.currentState!.validate()) return;

    try {
      await auth.login(
        email: _emailController.text,
        password: _passwordController.text,
      );

      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.bottomBar,
        (route) => false,
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      ToastUtils.showSnackbar(
        context: context,
        message: e.message ?? "Login failed",
        backgroundColor: Colors.red,
      );
    } catch (_) {
      if (!mounted) return;
      ToastUtils.showSnackbar(
        context: context,
        message: "Something went wrong",
        backgroundColor: Colors.red,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = Responsive.screenWidth(context);
    final h = Responsive.screenHeight(context);

    return Consumer<AuthViewModel>(
      builder: (context, auth, _) {
        return AbsorbPointer(
          absorbing: auth.isLoading,
          child: CustomPopScope(
            content: Scaffold(
              body: Container(
                width: double.infinity,
                height: double.infinity,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.primaryColor,
                      AppColors.navbarselectediconcolor,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: w * 0.08,
                    vertical: h * 0.08,
                  ),
                  child: Column(
                    children: [
                      SizedBox(
                        height: h * 0.2,
                        child: Image.asset(
                          "assets/images/logo.png",
                          fit: BoxFit.contain,
                        ),
                      ),
                      SizedBox(height: h * 0.03),
                      Text(
                        "Welcome Back",
                        style: TextStyle(
                          fontSize: w * 0.07,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: h * 0.01),
                      Text(
                        "Login to continue",
                        style: TextStyle(
                          fontSize: w * 0.04,
                          color: Colors.white70,
                        ),
                      ),
                      SizedBox(height: h * 0.05),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: w * 0.06,
                          vertical: h * 0.05,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(w * 0.08),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black26,
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            children: [
                              CustomTextField(
                                controller: _emailController,
                                hintText: "Enter your email",
                                icon: Icons.email,
                                keyboardType: TextInputType.emailAddress,
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return "Email is required";
                                  }
                                  final emailRegex = RegExp(
                                    r'^[^@]+@[^@]+\.[^@]+',
                                  );
                                  if (!emailRegex.hasMatch(value)) {
                                    return "Enter a valid email address";
                                  }
                                  return null;
                                },
                              ),
                              SizedBox(height: h * 0.025),
                              CustomTextField(
                                controller: _passwordController,
                                hintText: "Enter your password",
                                icon: Icons.lock,
                                isPassword: true,
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return "Password is required";
                                  }
                                  if (value.length < 6) {
                                    return "Password must be at least 6 characters";
                                  }
                                  return null;
                                },
                              ),
                              SizedBox(height: h * 0.04),
                              CustomButton(
                                text: "Login",
                                isLoading: auth.isLoading,
                                onPressed: () => _onLogin(context),
                              ),
                              SizedBox(height: h * 0.02),
                              Text(
                                "Connect to the internet to login",
                                style: TextStyle(
                                  color: Colors.black54,
                                  fontSize: w * 0.035,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
