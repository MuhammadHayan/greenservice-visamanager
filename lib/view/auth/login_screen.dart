import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:visamanager/utils/app_responsive.dart';
import 'package:visamanager/utils/app_routes.dart';
import 'package:visamanager/view/widgets/custom_snackbar.dart';
import 'package:visamanager/view/widgets/custom_button.dart';
import 'package:visamanager/view/widgets/custom_textfield.dart';
import 'package:visamanager/viewmodels/auth_provider.dart';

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
    final authProvider = context.read<Authprovider>();

    if (!_formKey.currentState!.validate()) return;

    try {
      final user = await authProvider.login(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      if (!mounted) return;
      if (user != null) {
        Navigator.pushNamedAndRemoveUntil(
          context,
          AppRoutes.home,
          (route) => false,
        );
      }
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      ToastUtils.showSnackbar(
        context: context,
        message: e.message ?? "Login failed",
        backgroundColor: Colors.red,
      );
    } catch (e) {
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

    return Consumer<Authprovider>(
      builder: (context, auth, _) {
        return AbsorbPointer(
          absorbing: auth.isLoading,
          child: Scaffold(
            body: Center(
              child: Container(
                width: w * 0.88,
                margin: EdgeInsets.only(
                  left: w * 0.05,
                  right: w * 0.05,
                  top: h * 0.04,
                  bottom: h * 0.01,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(w * 0.08),
                ),
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: w * 0.06,
                    vertical: h * 0.04,
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          height: h * 0.2,
                          child: Image.asset(
                            "assets/images/logo.png",
                            fit: BoxFit.contain,
                          ),
                        ),
                        SizedBox(height: h * 0.025),
                        Text(
                          "Welcome Back 👋",
                          style: TextStyle(
                            fontSize: w * 0.055,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        SizedBox(height: h * 0.03),

                        // Email
                        CustomTextField(
                          controller: _emailController,
                          hintText: "Enter your email",
                          icon: Icons.email,
                          keyboardType: TextInputType.emailAddress,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return "Email is required";
                            }
                            final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
                            if (!emailRegex.hasMatch(value)) {
                              return "Enter a valid email address";
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: h * 0.005),

                        // Password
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
                        SizedBox(height: h * 0.035),

                        // Login Button
                        CustomButton(
                          text: "Login",
                          isLoading: auth.isLoading,
                          onPressed: () => _onLogin(context),
                        ),
                        SizedBox(height: h * 0.07),

                        Text(
                          "Connect your internet to Login",
                          style: TextStyle(
                            color: Colors.black54,
                            fontSize: w * 0.035,
                          ),
                        ),
                      ],
                    ),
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
