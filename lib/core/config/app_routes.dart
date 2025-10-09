import 'package:flutter/material.dart';
import 'package:visamanager/features/agents/view/add_agent_screen.dart';
import 'package:visamanager/features/agents/view/agents_screen.dart';
import 'package:visamanager/features/auth/view/auth_manager.dart';
import 'package:visamanager/features/auth/view/login_screen.dart';
import 'package:visamanager/features/home/view/bottom_navbar.dart';
import 'package:visamanager/features/home/view/homescreen.dart';
import 'package:visamanager/features/users/view/edit_user_screen.dart';
import 'package:visamanager/features/users/view/view_userdetail_screen.dart';
import 'package:visamanager/features/users/view/add_user_screen.dart';
import 'package:visamanager/features/splash/view/splash_screen.dart';
import 'package:visamanager/core/widgets/custom_page_transition.dart';

class AppRoutes {
  static const String splash = '/splash';
  static const String auth = '/auth';
  static const String login = '/login';
  static const String home = '/home';
  static const String addagent = '/addAgent';
  static const String adduser = '/addUser';
  static const String viewuser = '/viewUser';
  static const String edituser = '/edituser'; // ✅ already declared
  static const String agents = '/agents';
  static const String bottombar = '/bottombar';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return CustomPageRoute(
          page: const SplashScreen(),
          transitionType: PageTransitionType.fade,
        );

      case auth:
        return CustomPageRoute(
          page: const AuthManager(),
          transitionType: PageTransitionType.slide,
        );

      case login:
        return CustomPageRoute(
          page: const LoginScreen(),
          transitionType: PageTransitionType.slide,
        );

      case home:
        return CustomPageRoute(
          page: const HomeScreen(),
          transitionType: PageTransitionType.scale,
        );

      case addagent:
        return CustomPageRoute(
          page: const AddAgentScreen(),
          transitionType: PageTransitionType.scale,
        );

      case adduser:
        return CustomPageRoute(
          page: const AddUserScreen(),
          transitionType: PageTransitionType.scale,
        );

      case viewuser:
        final args = settings.arguments;
        if (args is Map<String, dynamic>) {
          return CustomPageRoute(
            page: ViewUserDetailScreen(
              userData: args['data'] ?? {},
              userId: args['id'] ?? '',
            ),
            transitionType: PageTransitionType.scale,
          );
        } else if (args != null) {
          final doc = args as dynamic;
          return CustomPageRoute(
            page: ViewUserDetailScreen(
              userData: doc.data() as Map<String, dynamic>,
              userId: doc.id,
            ),
            transitionType: PageTransitionType.scale,
          );
        }
        return _errorRoute();

      case edituser: // ✅ NEW ROUTE
        final args = settings.arguments;
        if (args is Map<String, dynamic>) {
          return CustomPageRoute(
            page: UpdateUserScreen(
              userData: args['data'] ?? {},
              userId: args['id'] ?? '',
            ),
            transitionType: PageTransitionType.scale,
          );
        } else if (args != null) {
          final doc = args as dynamic;
          return CustomPageRoute(
            page: UpdateUserScreen(
              userData: doc.data() as Map<String, dynamic>,
              userId: doc.id,
            ),
            transitionType: PageTransitionType.scale,
          );
        }
        return _errorRoute();

      case agents:
        return CustomPageRoute(
          page: const AgentsScreen(),
          transitionType: PageTransitionType.scale,
        );

      case bottombar:
        return CustomPageRoute(
          page: const BottomNavBar(),
          transitionType: PageTransitionType.scale,
        );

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
