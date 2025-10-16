import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:visamanager/core/config/app_colors.dart';
import 'package:visamanager/core/config/app_responsive.dart';
import 'package:visamanager/core/config/app_routes.dart';
import 'package:visamanager/core/widgets/custom_appbar.dart';
import 'package:visamanager/core/widgets/custom_fabbutton.dart';
import 'package:visamanager/core/widgets/custom_searchbar.dart';
import 'package:visamanager/features/sub_agents/viewmodel/sub_agent_viewmodel.dart';

class SubAgents extends StatefulWidget {
  const SubAgents({super.key});

  @override
  State<SubAgents> createState() => _SubAgentsState();
}

class _SubAgentsState extends State<SubAgents> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = Responsive.screenWidth(context);
    final height = Responsive.screenHeight(context);
    final fontSize = Responsive.isMobile(context) ? 14.0 : 16.0;
    final provider = context.watch<SubAgentsProvider>();

    return Scaffold(
      appBar: const CustomAppBar(title: "Sub Agents"),
      backgroundColor: AppColors.scaffoldcolor,
      body: StreamBuilder<QuerySnapshot>(
        stream: provider.getSubAgents(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return Center(
              child: CircularProgressIndicator(color: AppColors.primaryColor),
            );
          }

          final agents = snapshot.data!.docs;

          // ✅ Auto-select first agent if none is selected
          if (agents.isNotEmpty && provider.selectedAgentId == null) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              provider.selectAgent(agents.first.id);
            });
          }

          if (agents.isEmpty) {
            return const Center(
              child: Text(
                "No Sub Agents found.",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
            );
          }

          final selectedAgentId = provider.selectedAgentId;

          return Column(
            children: [
              // ✅ Reusable Search Bar with working controller
              ReusableSearchBar(
                controller: _searchController,
                primaryColor: AppColors.primaryColor,
                onChanged: provider.updateSearchQuery,
              ),

              // 🔹 Sub Agent Chips with Gradient
              SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: width * 0.04,
                  vertical: height * 0.01,
                ),
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: agents.map((agent) {
                    final isSelected = selectedAgentId == agent.id;
                    return Padding(
                      padding: EdgeInsets.symmetric(horizontal: width * 0.005),
                      child: GestureDetector(
                        onTap: () => provider.selectAgent(agent.id),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          padding: EdgeInsets.symmetric(
                            horizontal: width * 0.04,
                            vertical: height * 0.012,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(width * 0.06),
                            gradient: isSelected
                                ? LinearGradient(
                                    colors: [
                                      AppColors.primaryColor,
                                      AppColors.navbarselectediconcolor,
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  )
                                : null,
                            color: isSelected ? null : Colors.grey.shade200,
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: AppColors.primaryColor.withValues(
                                        alpha: 0.3,
                                      ),
                                      blurRadius: 6,
                                      offset: const Offset(0, 3),
                                    ),
                                  ]
                                : [],
                          ),
                          child: Text(
                            agent["name"],
                            style: TextStyle(
                              fontSize: fontSize,
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.w500,
                              color: isSelected ? Colors.white : Colors.black87,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              // 🔹 Filtered User List
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: provider.getUsersForSelectedAgent(),
                  builder: (context, userSnapshot) {
                    if (!userSnapshot.hasData) {
                      return Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primaryColor,
                        ),
                      );
                    }

                    // ✅ Map + Filter users based on search query
                    final allUsers = provider.mapUsers(userSnapshot.data!);
                    final users = provider.filterUsers(allUsers);

                    if (users.isEmpty) {
                      return Center(
                        child: Text(
                          "No users match your search.",
                          style: TextStyle(
                            fontSize: fontSize + 1,
                            color: Colors.grey[700],
                          ),
                        ),
                      );
                    }

                    return AnimatedSwitcher(
                      duration: const Duration(milliseconds: 400),
                      switchInCurve: Curves.easeIn,
                      switchOutCurve: Curves.easeOut,
                      child: ListView.builder(
                        key: ValueKey(users.length),
                        padding: EdgeInsets.symmetric(
                          horizontal: width * 0.04,
                          vertical: height * 0.005,
                        ),
                        itemCount: users.length,
                        itemBuilder: (context, index) {
                          final user = users[index];
                          return Container(
                            margin: const EdgeInsets.only(bottom: 5),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.05),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: AppColors.primaryColor
                                    .withValues(alpha: 0.4),
                                radius: 22,
                                child: Text(
                                  "${index + 1}",
                                  style: TextStyle(
                                    color: AppColors.primaryColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              title: Text(
                                user.name,
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: fontSize + 1,
                                ),
                              ),
                              subtitle: Text(
                                "Passport: ${user.passportNumber}",
                                style: TextStyle(
                                  color: Colors.grey[700],
                                  fontSize: fontSize - 1,
                                ),
                              ),
                              trailing: Icon(
                                Icons.arrow_forward_ios,
                                size: 18,
                                color: AppColors.primaryColor,
                              ),
                              onTap: () {
                                Navigator.pushNamed(
                                  context,
                                  AppRoutes.viewUser,
                                  arguments: user,
                                );
                              },
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: ModernFAB(
        label: "Add User",
        icon: Icons.person_add_rounded,
        onPressed: () {
          Navigator.pushNamed(
            context,
            AppRoutes.addUser,
            arguments: {'agentType': 'Sub Agent'},
          );
        },
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}
