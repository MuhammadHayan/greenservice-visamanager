import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:visamanager/core/config/app_colors.dart';
import 'package:visamanager/features/auth/services/auth_service.dart';
import 'package:visamanager/core/widgets/custom_dialouge.dart'; // Modern custom dialog

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool showLogo;
  final bool showLogout;
  final bool showBackButton;

  const CustomAppBar({
    super.key,
    required this.title,
    this.showLogo = true,
    this.showLogout = true,
    this.showBackButton = false,
  });

  Future<void> _confirmSignOut(BuildContext context) async {
    await CustomDialog.show(
      context: context,
      title: "Sign Out?",
      message: "Do you really want to sign out from your account?",
      confirmText: "Sign Out",
      cancelText: "Cancel",
      confirmColor: Colors.redAccent,
      icon: Icons.logout_rounded,
      onConfirm: () async {
        final authService = AuthService();
        await authService.signOut();
        if (context.mounted) {
          Navigator.pushNamedAndRemoveUntil(
            context,
            "/login",
            (route) => false,
          );
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 600;

    return PreferredSize(
      preferredSize: const Size.fromHeight(kToolbarHeight + 8),
      child: ClipRRect(
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.primaryColor.withValues(alpha: 0.95),
                AppColors.navbarselectediconcolor.withValues(alpha: 0.85),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Stack(
            children: [
              // 💎 Subtle glass overlay
              BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
                child: Container(color: Colors.white.withValues(alpha: 0.05)),
              ),

              // 🌈 Main AppBar content
              AppBar(
                backgroundColor: Colors.transparent,
                elevation: 0, // ✅ removes shadow
                shadowColor: Colors.transparent, // ✅ ensures no line
                centerTitle: true,
                automaticallyImplyLeading: false,

                // 🔙 Back button or Logo
                leading: showBackButton
                    ? IconButton(
                        icon: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: Colors.white,
                        ),
                        onPressed: () => Navigator.pop(context),
                      )
                    : (showLogo
                          ? Padding(
                              padding: EdgeInsets.only(left: width * 0.03),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 400),
                                curve: Curves.easeOutCubic,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.9),
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: 0.1,
                                      ),
                                      blurRadius: 8,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(6),
                                  child: Image.asset(
                                    "assets/images/logo.png",
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ),
                            )
                          : null),

                // 🔤 Title
                title: Text(
                  title,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: isMobile ? 20 : 22,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                    shadows: [
                      Shadow(
                        color: Colors.black.withValues(alpha: 0.25),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                ),

                // 🚪 Logout Button
                actions: showLogout
                    ? [
                        Padding(
                          padding: EdgeInsets.only(right: width * 0.025),
                          child: IconButton(
                            tooltip: "Sign Out",
                            icon: const Icon(
                              Icons.logout_rounded,
                              color: Colors.white,
                              size: 26,
                            ),
                            onPressed: () => _confirmSignOut(context),
                          ),
                        ),
                      ]
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 8);
}
