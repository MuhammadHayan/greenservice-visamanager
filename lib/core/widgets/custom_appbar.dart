import 'package:flutter/material.dart';
import 'package:visamanager/core/config/app_colors.dart';
import 'package:visamanager/core/services/auth_service.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;

  const CustomAppBar({super.key, required this.title});
  Future<void> _signOut(BuildContext context) async {
    final authService = AuthService();
    await authService.signOut();
    if (context.mounted) {
      Navigator.pushNamedAndRemoveUntil(context, "/login", (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    return AppBar(
      centerTitle: true,
      forceMaterialTransparency: true,
      automaticallyImplyLeading: false,
      leading: Padding(
        padding: EdgeInsets.all(width * 0.02),
        child: Image.asset("assets/images/logo.png", fit: BoxFit.contain),
      ),
      title: Text(title),
      actions: [
        IconButton(
          icon: Icon(Icons.logout, color: AppColors.primaryColor),
          tooltip: "Sign Out",
          onPressed: () => _signOut(context),
        ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
