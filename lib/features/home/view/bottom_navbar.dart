import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:visamanager/core/config/app_colors.dart';
import 'package:visamanager/core/widgets/custom_pop_scope.dart';
import 'package:visamanager/features/agents/view/agents_screen.dart';
import 'package:visamanager/features/home/view/homescreen.dart';
import 'package:visamanager/features/home/viewmodel/bottom_navbar_viewmodel.dart';

class BottomNavBar extends StatelessWidget {
  const BottomNavBar({super.key});

  final List<Widget> _screens = const [
    HomeScreen(), // Tab 1: Users
    AgentsScreen(), // Tab 2: Agents
  ];

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => BottomNavProvider(),
      child: Consumer<BottomNavProvider>(
        builder: (context, provider, _) {
          return CustomPopScope(
            content: Scaffold(
              body: _screens[provider.selectedIndex],
              bottomNavigationBar: BottomNavigationBar(
                currentIndex: provider.selectedIndex,
                onTap: provider.updateIndex,
                backgroundColor: AppColors.primaryColor,
                selectedItemColor:
                    AppColors.secondaryColor, // 🔵 selected color
                unselectedItemColor: Colors.grey, // ⚪ unselected color
                selectedLabelStyle: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
                unselectedLabelStyle: const TextStyle(
                  fontWeight: FontWeight.w400,
                ),
                items: const [
                  BottomNavigationBarItem(
                    icon: Icon(Icons.people),
                    label: "Users",
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.folder),
                    label: "Agents",
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
