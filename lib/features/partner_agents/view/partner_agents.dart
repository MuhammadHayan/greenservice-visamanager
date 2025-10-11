import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:visamanager/core/config/app_colors.dart';
import 'package:visamanager/core/config/app_responsive.dart';
import 'package:visamanager/core/config/app_routes.dart';
import 'package:visamanager/core/widgets/custom_appbar.dart';
import 'package:visamanager/features/partner_agents/viewmodel/partner_agents_viewmodel.dart';

class PartnerAgents extends StatelessWidget {
  const PartnerAgents({super.key});

  @override
  Widget build(BuildContext context) {
    final width = Responsive.screenWidth(context);
    final height = Responsive.screenHeight(context);

    final chipSpacing = width * 0.02;
    final horizontalPadding = width * 0.04;
    final verticalPadding = height * 0.015;
    final double fontSize = Responsive.isMobile(context) ? 14.0 : 18.0;

    final provider = context.watch<PartnerAgentsProvider>();

    return Scaffold(
      appBar: const CustomAppBar(title: "Partner Agents"),
      body: StreamBuilder<QuerySnapshot>(
        stream: provider.getPartnerAgents(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return Center(
              child: CircularProgressIndicator(color: AppColors.primaryColor),
            );
          }

          final agents = snapshot.data!.docs;

          // ✅ Auto-select first agent on initial load
          if (agents.isNotEmpty && provider.selectedAgentId == null) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              provider.selectAgent(agents.first.id);
            });
          }

          if (agents.isEmpty) {
            return const Center(child: Text("No Partner Agents found."));
          }

          final selectedAgentId = provider.selectedAgentId;

          return Column(
            children: [
              // 🔹 Partner Agent Chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(
                  horizontal: horizontalPadding,
                  vertical: verticalPadding,
                ),
                child: Row(
                  children: agents.map((agent) {
                    final isSelected = selectedAgentId == agent.id;
                    return Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: chipSpacing / 2,
                      ),
                      child: ChoiceChip(
                        label: Text(
                          agent["name"],
                          style: TextStyle(
                            fontSize: fontSize,
                            color: isSelected ? Colors.white : Colors.black87,
                          ),
                        ),
                        selected: isSelected,
                        checkmarkColor: Colors.white,
                        selectedColor: AppColors.primaryColor,
                        onSelected: (_) => provider.selectAgent(agent.id),
                      ),
                    );
                  }).toList(),
                ),
              ),

              // 🔹 Users of Selected Agent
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

                    final users = provider.mapUsers(userSnapshot.data!);

                    if (users.isEmpty) {
                      return Center(
                        child: Text(
                          "No users found",
                          style: TextStyle(fontSize: fontSize),
                        ),
                      );
                    }

                    return ListView.builder(
                      itemCount: users.length,
                      itemBuilder: (context, index) {
                        final user = users[index];
                        return ListTile(
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: horizontalPadding,
                          ),
                          leading: CircleAvatar(
                            backgroundColor: AppColors.primaryColor,
                            child: Text(
                              "${index + 1}",
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                          title: Text(
                            user.name,
                            style: TextStyle(
                              fontSize: fontSize + 2,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          subtitle: Text(
                            "Passport: ${user.passportNumber}",
                            style: TextStyle(fontSize: fontSize),
                          ),
                          onTap: () {
                            Navigator.pushNamed(
                              context,
                              AppRoutes.viewUser,
                              arguments: user,
                            );
                          },
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primaryColor,
        child: const Icon(Icons.person_add, color: Colors.white),
        onPressed: () {
          Navigator.pushNamed(context, AppRoutes.addUser);
        },
      ),
    );
  }
}
