import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:visamanager/core/config/app_colors.dart';
import 'package:visamanager/core/config/app_responsive.dart';
import 'package:visamanager/core/services/auth_service.dart';
import 'package:visamanager/features/home/viewmodel/home_viewmodel.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> _signOut(BuildContext context) async {
    final authService = AuthService();
    await authService.signOut();
    if (context.mounted) {
      Navigator.pushNamedAndRemoveUntil(context, "/login", (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = Responsive.screenWidth(context);
    final height = Responsive.screenHeight(context);

    final chipSpacing = width * 0.02;
    final horizontalPadding = width * 0.04;
    final verticalPadding = height * 0.015;
    final fontSize = Responsive.isMobile(context) ? 14.0 : 18.0;

    final provider = context.watch<HomeProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Dashboard"),
        centerTitle: true,
        automaticallyImplyLeading: false,
        leading: Padding(
          padding: EdgeInsets.all(width * 0.02),
          child: Image.asset("assets/images/logo.png", fit: BoxFit.contain),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: "Sign Out",
            onPressed: () => _signOut(context),
          ),
        ],
      ),
      body: Column(
        children: [
          // 🔹 Chips Row
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection("agents").snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: SizedBox());
              }

              final agents = snapshot.data!.docs;

              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(
                  horizontal: horizontalPadding,
                  vertical: verticalPadding,
                ),
                child: Row(
                  children: [
                    ChoiceChip(
                      label: Text(
                        "All",
                        style: TextStyle(
                          fontSize: fontSize,
                          color: provider.selectedAgentId == null
                              ? Colors.white
                              : Colors.black87,
                        ),
                      ),
                      selected: provider.selectedAgentId == null,
                      checkmarkColor: Colors.white, // ✅ Tick color
                      selectedColor: AppColors.primaryColor,
                      onSelected: (_) => provider.selectAgent(null),
                    ),
                    SizedBox(width: chipSpacing),
                    ...agents.map((agent) {
                      final isSelected = provider.selectedAgentId == agent.id;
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
                          checkmarkColor: Colors.white, // ✅ Tick color
                          selectedColor: AppColors.primaryColor,
                          onSelected: (_) => provider.selectAgent(agent.id),
                        ),
                      );
                    }),
                  ],
                ),
              );
            },
          ),

          // 🔹 User List
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: provider.selectedAgentId == null
                  ? FirebaseFirestore.instance.collection("users").snapshots()
                  : FirebaseFirestore.instance
                        .collection("users")
                        .where("agentId", isEqualTo: provider.selectedAgentId)
                        .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return Center(
                    child: CircularProgressIndicator(
                      color: AppColors.primaryColor,
                    ),
                  );
                }

                final users = snapshot.data!.docs;

                if (users.isEmpty) {
                  return Center(
                    child: Text(
                      "No users found.",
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
                        child: Center(
                          child: Text(
                            "${index + 1}",
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                      title: Text(
                        user["name"],
                        style: TextStyle(
                          fontSize: fontSize + 2,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      subtitle: Text(
                        "Passport: ${user["passportNumber"]}",
                        style: TextStyle(fontSize: fontSize),
                      ),
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          "/viewUser",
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
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primaryColor,
        child: const Icon(Icons.person_add, color: Colors.white),
        onPressed: () {
          Navigator.pushNamed(context, "/addUser");
        },
      ),
    );
  }
}
