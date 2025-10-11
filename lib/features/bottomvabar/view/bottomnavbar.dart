import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:convex_bottom_bar/convex_bottom_bar.dart';
import 'package:visamanager/core/config/app_colors.dart';
import 'package:visamanager/core/widgets/custom_pop_scope.dart';
import 'package:visamanager/features/agents/view/agents_screen.dart';
import 'package:visamanager/features/bottomvabar/viewmodel/bottom_navbar_viewmodel.dart';
import 'package:visamanager/features/partner_agents/view/partner_agents.dart';
import 'package:visamanager/features/subagents/view/sub_agents.dart';

class BottomNavBar extends StatelessWidget {
  const BottomNavBar({super.key});

  final List<Widget> _screens = const [
    PartnerAgents(), // Tab 1
    SubAgents(), // Tab 2
    AgentsScreen(), // Tab 3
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
              bottomNavigationBar: DefaultTextStyle(
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
                child: ConvexAppBar(
                  backgroundColor: AppColors.primaryColor,
                  activeColor: AppColors.secondaryColor,
                  color: Colors.grey.shade300,
                  height: 60,
                  style: TabStyle.react,
                  items: const [
                    /// 🧑‍🤝‍🧑 Partner Agents
                    TabItem(
                      icon: Icons.handshake_outlined,
                      activeIcon: Icons.handshake,
                      title: 'Partner Agents',
                    ),

                    /// 👥 Sub Agents
                    TabItem(
                      icon: Icons.group_outlined,
                      activeIcon: Icons.group,
                      title: 'Sub Agents',
                    ),

                    /// 🗂️ All Agents
                    TabItem(
                      icon: Icons.business_outlined,
                      activeIcon: Icons.business,
                      title: 'Agents',
                    ),
                  ],
                  initialActiveIndex: provider.selectedIndex,
                  onTap: provider.updateIndex,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
