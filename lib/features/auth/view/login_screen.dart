import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:visamanager/core/config/app_responsive.dart';
import 'package:visamanager/core/config/app_routes.dart';
import 'package:visamanager/core/widgets/custom_pop_scope.dart';
import 'package:visamanager/core/widgets/custom_snackbar.dart';
import 'package:visamanager/core/widgets/custom_button.dart';
import 'package:visamanager/core/config/app_colors.dart';
import 'package:visamanager/core/widgets/custom_textfield.dart';
import 'package:visamanager/features/auth/viewmodel/auth_viewmodel.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _onLogin(BuildContext context) async {
    final auth = context.read<AuthViewModel>();

    if (!_formKey.currentState!.validate()) return;

    try {
      // Capture context reference early
      final currentContext = context;

      await auth.login(
        email: "visamanagers@gmail.com",
        password: _passwordController.text,
      );

      if (!currentContext.mounted) return;

      Navigator.pushNamedAndRemoveUntil(
        currentContext,
        AppRoutes.bottomBar,
        (route) => false,
      );
    } on FirebaseAuthException catch (e) {
      if (!context.mounted) return;
      ToastUtils.showSnackbar(
        context: context,
        message: e.message ?? "Login failed",
        backgroundColor: Colors.red,
      );
    } catch (_) {
      if (!context.mounted) return;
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
              backgroundColor: AppColors.scaffoldcolor,
              body: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: w * 0.08,
                  vertical: h * 0.08,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Logo
                    SizedBox(
                      height: h * 0.18,
                      child: Image.asset(
                        "assets/images/logo.png",
                        fit: BoxFit.contain,
                      ),
                    ),
                    SizedBox(height: h * 0.03),

                    // Headings
                    Text(
                      "Welcome Back 👋",
                      style: TextStyle(
                        fontSize: w * 0.07,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryColor,
                        letterSpacing: 0.5,
                      ),
                    ),
                    SizedBox(height: h * 0.008),
                    Text(
                      "Login to continue",
                      style: TextStyle(
                        fontSize: w * 0.04,
                        color: Colors.grey[700],
                      ),
                    ),
                    SizedBox(height: h * 0.05),

                    // 🔹 Gradient Form Container
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(
                        horizontal: w * 0.06,
                        vertical: h * 0.045,
                      ),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppColors.secondaryColor.withValues(alpha: 0.4),
                            Colors.white,
                            AppColors.navbarselectediconcolor.withValues(
                              alpha: 0.25,
                            ),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            // (Keep email commented for future use)
                            // TextFormField(
                            //   controller: _emailController,
                            //   decoration: InputDecoration(
                            //     labelText: "Email",
                            //     prefixIcon: const Icon(Icons.email_outlined),
                            //     border: OutlineInputBorder(
                            //       borderRadius: BorderRadius.circular(12),
                            //     ),
                            //   ),
                            //   validator: (value) {
                            //     if (value == null || value.isEmpty) {
                            //       return "Email is required";
                            //     }
                            //     final emailRegex =
                            //         RegExp(r'^[^@]+@[^@]+\.[^@]+');
                            //     if (!emailRegex.hasMatch(value)) {
                            //       return "Enter a valid email address";
                            //     }
                            //     return null;
                            //   },
                            // ),
                            // SizedBox(height: h * 0.025),

                            // Password Field
                            TextFormField(
                              controller: _passwordController,
                              obscureText: _obscurePassword,
                              decoration: buildAppInputDecoration(
                                context: context,
                                hintText: "Password",
                                prefixIcon: Icons.lock_outline_rounded,
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility_off_outlined
                                        : Icons.visibility_outlined,
                                    color: AppColors.primaryColor,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _obscurePassword = !_obscurePassword;
                                    });
                                  },
                                ),
                              ),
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

                            // Login Button
                            CustomButton(
                              text: "Login",
                              isLoading: auth.isLoading,
                              onPressed: () => _onLogin(context),
                            ),

                            SizedBox(height: h * 0.03),
                            Text(
                              "Connect to the internet to login",
                              style: TextStyle(
                                color: Colors.grey[700],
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
        );
      },
    );
  }
}
