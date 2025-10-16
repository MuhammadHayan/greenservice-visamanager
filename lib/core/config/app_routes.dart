import 'package:flutter/material.dart';
import 'package:visamanager/core/widgets/custom_page_transition.dart';
import 'package:visamanager/features/agents/view/add_agent_screen.dart';
import 'package:visamanager/features/agents/view/agents_screen.dart';
import 'package:visamanager/features/auth/view/auth_manager.dart';
import 'package:visamanager/features/auth/view/login_screen.dart';
import 'package:visamanager/features/bottomvabar/view/bottomnavbar.dart';
import 'package:visamanager/features/users/model/user_model.dart';
import 'package:visamanager/features/users/view/add_user_screen.dart';
import 'package:visamanager/features/users/view/edit_user_screen.dart';
import 'package:visamanager/features/users/view/view_userdetail_screen.dart';
import 'package:visamanager/features/splash/view/splash_screen.dart';

class AppRoutes {
  static const String splash = '/splash';
  static const String auth = '/auth';
  static const String login = '/login';
  static const String addAgent = '/addAgent';
  static const String addUser = '/addUser';
  static const String viewUser = '/viewUser';
  static const String editUser = '/editUser';
  static const String agents = '/agents';
  static const String bottomBar = '/bottomBar';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      // ✅ Splash
      case splash:
        return CustomPageRoute(
          page: const SplashScreen(),
          transitionType: PageTransitionType.fade,
        );

      // ✅ Auth Manager
      case auth:
        return CustomPageRoute(
          page: const AuthManager(),
          transitionType: PageTransitionType.slide,
        );

      // ✅ Login
      case login:
        return CustomPageRoute(
          page: const LoginScreen(),
          transitionType: PageTransitionType.slide,
        );

      // ✅ Add Agent
      case addAgent:
        return CustomPageRoute(
          page: const AddAgentScreen(),
          transitionType: PageTransitionType.scale,
        );

      // ✅ Add User
      case addUser:
        return CustomPageRoute(
          page: const AddUserScreen(),
          transitionType: PageTransitionType.scale,
          settings: settings, // ✅ Add this
        );

      // ✅ View User Detail
      case viewUser:
        final args = settings.arguments;
        if (args is UserModel) {
          return CustomPageRoute(
            page: ViewUserDetailScreen.fromModel(args),
            transitionType: PageTransitionType.scale,
          );
        }
        return _errorRoute();

      // ✅ Edit (Update) User
      case editUser:
        final args = settings.arguments;
        if (args is UserModel) {
          return CustomPageRoute(
            page: UpdateUserScreen(user: args),
            transitionType: PageTransitionType.scale,
          );
        }
        return _errorRoute();

      // ✅ Agents List
      case agents:
        return CustomPageRoute(
          page: const AgentsScreen(),
          transitionType: PageTransitionType.scale,
        );

      // ✅ Bottom Navigation Bar
      case bottomBar:
        return CustomPageRoute(
          page: const BottomNavBar(),
          transitionType: PageTransitionType.scale,
        );

      // ❌ Unknown Route
      default:
        return _errorRoute();
    }
  }

  static MaterialPageRoute _errorRoute() {
    return MaterialPageRoute(
      builder: (_) =>
          const Scaffold(body: Center(child: Text("Page not found"))),
    );
  }
}
