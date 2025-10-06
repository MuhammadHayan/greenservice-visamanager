import 'package:flutter/material.dart';
import 'package:visamanager/features/auth/view/auth_manager.dart';
import 'package:visamanager/features/auth/view/login_screen.dart';
import 'package:visamanager/features/home/view/homescreen.dart';
import 'package:visamanager/features/splash/view/splash_screen.dart';
import 'package:visamanager/core/widgets/custom_page_transition.dart';

class AppRoutes {
  static const String splash = '/splash';
  static const String auth = '/auth';
  static const String login = '/login';
  static const String home = '/home';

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
          page: const Homescreen(),
          transitionType: PageTransitionType.scale,
        );

      default:
        return MaterialPageRoute(
          builder: (_) =>
              const Scaffold(body: Center(child: Text("Page not found"))),
        );
    }
  }
}
