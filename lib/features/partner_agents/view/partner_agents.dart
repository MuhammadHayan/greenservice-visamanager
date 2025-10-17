import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:visamanager/core/config/app_colors.dart';
import 'package:visamanager/core/config/app_responsive.dart';
import 'package:visamanager/core/config/app_routes.dart';
import 'package:visamanager/core/widgets/custom_appbar.dart';
import 'package:visamanager/core/widgets/custom_fabbutton.dart';
import 'package:visamanager/core/widgets/custom_searchbar.dart';
import 'package:visamanager/features/partner_agents/viewmodel/partner_agents_viewmodel.dart';

class PartnerAgents extends StatefulWidget {
  const PartnerAgents({super.key});

  @override
  State<PartnerAgents> createState() => _PartnerAgentsState();
}

class _PartnerAgentsState extends State<PartnerAgents> {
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
    final provider = context.watch<PartnerAgentsProvider>();

    return Scaffold(
      appBar: const CustomAppBar(title: "Partner Agents"),
      backgroundColor: AppColors.scaffoldcolor,
      body: StreamBuilder<QuerySnapshot>(
        stream: provider.getPartnerAgents(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return Center(
              child: CircularProgressIndicator(color: AppColors.primaryColor),
            );
          }

          final agents = snapshot.data!.docs;

          // ✅ Auto-select the first agent if none selected
          if (agents.isNotEmpty && provider.selectedAgentId == null) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              final firstAgent = agents.first;
              provider.selectAgent(firstAgent.id, firstAgent['name']);
            });
          }

          if (agents.isEmpty) {
            return const Center(child: Text("No Partner Agents found."));
          }

          final selectedAgentId = provider.selectedAgentId;

          return Column(
            children: [
              // ✅ Reusable Search Bar
              ReusableSearchBar(
                controller: _searchController,
                primaryColor: AppColors.primaryColor,
                onChanged: provider.updateSearchQuery,
              ),

              // 🔹 Agent Chips with Gradient
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(
                  horizontal: width * 0.04,
                  vertical: height * 0.01,
                ),
                child: Row(
                  children: agents.map((agent) {
                    final isSelected = selectedAgentId == agent.id;
                    return Padding(
                      padding: EdgeInsets.symmetric(horizontal: width * 0.01),
                      child: GestureDetector(
                        onTap: () =>
                            provider.selectAgent(agent.id, agent['name']),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          padding: EdgeInsets.symmetric(
                            horizontal: width * 0.04,
                            vertical: height * 0.015,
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

              // 🔹 User List for selected agent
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

                    final allUsers = provider.mapUsers(userSnapshot.data!);
                    final users = provider.filterUsers(allUsers);

                    if (users.isEmpty) {
                      return Center(
                        child: Text(
                          "No users found for this agent.",
                          style: TextStyle(
                            fontSize: fontSize + 1,
                            color: Colors.grey[700],
                          ),
                        ),
                      );
                    }

                    return AnimatedSwitcher(
                      duration: const Duration(milliseconds: 400),
                      child: ListView.builder(
                        key: ValueKey(users.length),
                        padding: EdgeInsets.symmetric(horizontal: width * 0.04),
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
            arguments: {'agentType': 'Partner Agent'},
          );
        },
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}
