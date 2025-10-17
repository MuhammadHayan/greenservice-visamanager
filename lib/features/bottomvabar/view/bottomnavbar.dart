import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:visamanager/core/config/app_colors.dart';
import 'package:visamanager/core/widgets/custom_pop_scope.dart';
import 'package:visamanager/features/agents/view/agents_screen.dart';
import 'package:visamanager/features/bottomvabar/viewmodel/bottom_navbar_viewmodel.dart';
import 'package:visamanager/features/office/view/office.dart';
import 'package:visamanager/features/partner_agents/view/partner_agents.dart';
import 'package:visamanager/features/sub_agents/view/sub_agents.dart';

class BottomNavBar extends StatelessWidget {
  const BottomNavBar({super.key});

  static const _items = <_NavItem>[
    _NavItem(
      icon: Icons.handshake_outlined,
      activeIcon: Icons.handshake_rounded,
      label: 'Office',
    ),
    _NavItem(
      icon: Icons.handshake_outlined,
      activeIcon: Icons.handshake_rounded,
      label: 'Partners',
    ),
    _NavItem(
      icon: Icons.group_outlined,
      activeIcon: Icons.group_rounded,
      label: 'Sub Agents',
    ),
    _NavItem(
      icon: Icons.business_outlined,
      activeIcon: Icons.business_rounded,
      label: 'All Agents',
    ),
  ];

  final List<Widget> _screens = const [
    OfficeScreen(),
    PartnerAgents(),
    SubAgents(),
    AgentsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => BottomNavProvider(),
      child: Consumer<BottomNavProvider>(
        builder: (context, provider, _) {
          final selected = provider.selectedIndex;
          final width = MediaQuery.of(context).size.width;
          final isMobile = width < 600;

          return CustomPopScope(
            content: Scaffold(
              // extendBody: true,
              body: _screens[selected],

              // ✅ SafeArea added to avoid FAB overlap
              bottomNavigationBar: SafeArea(
                minimum: EdgeInsets.only(bottom: isMobile ? 0 : 12),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(12, 6, 12, isMobile ? 8 : 14),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                      child: Container(
                        height: isMobile ? 75 : 76,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppColors.primaryColor.withValues(alpha: 0.92),
                              AppColors.navbarselectediconcolor.withValues(
                                alpha: 0.85,
                              ),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primaryColor.withValues(
                                alpha: 0.22,
                              ),
                              blurRadius: 18,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: List.generate(_items.length, (index) {
                            final item = _items[index];
                            final active = index == selected;
                            return _BottomNavButton(
                              item: item,
                              active: active,
                              labelStyle: TextStyle(
                                color: active
                                    ? Colors.white
                                    : Colors.white.withValues(alpha: 0.85),
                                fontWeight: FontWeight.w600,
                                fontSize: isMobile ? 12 : 13,
                              ),
                              onTap: () => provider.updateIndex(index),
                              primaryColor: AppColors.primaryColor,
                              accentColor: AppColors.secondaryColor,
                              isMobile: isMobile,
                            );
                          }),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });
}

class _BottomNavButton extends StatelessWidget {
  final _NavItem item;
  final bool active;
  final VoidCallback onTap;
  final TextStyle labelStyle;
  final Color primaryColor;
  final Color accentColor;
  final bool isMobile;

  const _BottomNavButton({
    required this.item,
    required this.active,
    required this.onTap,
    required this.labelStyle,
    required this.primaryColor,
    required this.accentColor,
    required this.isMobile,
  });

  @override
  Widget build(BuildContext context) {
    final iconSize = isMobile ? 22.0 : 24.0;
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: isMobile ? 0 : 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ✨ Animated Icon with stronger glow
              TweenAnimationBuilder<double>(
                tween: Tween(
                  begin: active ? 1.1 : 1.0,
                  end: active ? 1.1 : 1.0,
                ),
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutCubic,
                builder: (context, scale, _) {
                  return Transform.scale(
                    scale: scale,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // 🌟 More visible active glow
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          width: active ? iconSize * 2.6 : 0,
                          height: active ? iconSize * 2.6 : 0,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: active
                                ? RadialGradient(
                                    colors: [
                                      accentColor.withValues(alpha: 0.55),
                                      primaryColor.withValues(alpha: 0.25),
                                    ],
                                    radius: 0.9,
                                  )
                                : null,
                          ),
                        ),

                        Icon(
                          active ? item.activeIcon : item.icon,
                          size: iconSize,
                          color: active
                              ? Colors.white
                              : Colors.white.withValues(alpha: 0.9),
                        ),
                      ],
                    ),
                  );
                },
              ),

              // 🏷 Label
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 220),
                style: labelStyle,
                child: Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
