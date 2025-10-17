import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:visamanager/features/agents/viewmodel/agents_viewmodel.dart';
import 'package:visamanager/features/bottomvabar/viewmodel/bottom_navbar_viewmodel.dart';
import 'package:visamanager/features/office/viewmodel/office_viewmodel.dart';
import 'package:visamanager/features/partner_agents/viewmodel/partner_agents_viewmodel.dart';
import 'package:visamanager/features/sub_agents/viewmodel/sub_agent_viewmodel.dart';
import 'package:visamanager/features/users/viewmodel/users_viewmodel.dart';
import 'package:visamanager/firebase_options.dart';
import 'package:visamanager/core/config/app_routes.dart';
import 'package:visamanager/core/config/app_theme.dart';
import 'package:visamanager/features/auth/viewmodel/auth_viewmodel.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthViewModel()),
        ChangeNotifierProvider(create: (_) => AgentsViewModel()),
        ChangeNotifierProvider(create: (_) => UsersViewModel()),
        ChangeNotifierProvider(create: (_) => BottomNavProvider()),
        ChangeNotifierProvider(create: (_) => PartnerAgentsProvider()),
        ChangeNotifierProvider(create: (_) => SubAgentsProvider()),
        ChangeNotifierProvider(create: (_) => OfficeViewModel()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'GS Office',
      theme: AppTheme.lightTheme,
      onGenerateRoute: AppRoutes.generateRoute,
      initialRoute: AppRoutes.splash,
    );
  }
}
