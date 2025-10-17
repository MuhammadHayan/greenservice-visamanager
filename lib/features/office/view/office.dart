import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:visamanager/core/config/app_colors.dart';
import 'package:visamanager/core/config/app_responsive.dart';
import 'package:visamanager/core/config/app_routes.dart';
import 'package:visamanager/core/widgets/custom_appbar.dart';
import 'package:visamanager/core/widgets/custom_fabbutton.dart';
import 'package:visamanager/core/widgets/custom_searchbar.dart';
import 'package:visamanager/features/office/viewmodel/office_viewmodel.dart';
import 'package:visamanager/features/users/model/user_model.dart';

class OfficeScreen extends StatefulWidget {
  const OfficeScreen({super.key});

  @override
  State<OfficeScreen> createState() => _OfficeScreenState();
}

class _OfficeScreenState extends State<OfficeScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<OfficeViewModel>();
    final width = Responsive.screenWidth(context);
    final fontSize = Responsive.isMobile(context) ? 14.0 : 16.0;

    return Scaffold(
      appBar: const CustomAppBar(title: "Office Users"),
      backgroundColor: AppColors.scaffoldcolor,
      body: Column(
        children: [
          ReusableSearchBar(
            controller: _searchController,
            primaryColor: AppColors.primaryColor,
            onChanged: provider.updateSearchQuery,
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: provider.officeUsers,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(child: Text("Error loading data"));
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(
                    child: CircularProgressIndicator(
                      color: AppColors.primaryColor,
                    ),
                  );
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(
                    child: Text("No users found for Office."),
                  );
                }

                final filteredUsers = provider.filterUsers(snapshot.data!);

                if (filteredUsers.isEmpty) {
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

                return ListView.builder(
                  padding: EdgeInsets.symmetric(horizontal: width * 0.04),
                  itemCount: filteredUsers.length,
                  itemBuilder: (context, index) {
                    final user = filteredUsers[index];
                    final data = user.data() as Map<String, dynamic>;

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
                          backgroundColor: AppColors.primaryColor.withValues(
                            alpha: 0.4,
                          ),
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
                          data['name'] ?? '',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: fontSize + 1,
                          ),
                        ),
                        subtitle: Text(
                          "Passport: ${data['passportNumber'] ?? '-'}",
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
                          final user = UserModel.fromDoc(
                            snapshot.data!.docs[index],
                          );
                          Navigator.pushNamed(
                            context,
                            AppRoutes.viewUser,
                            arguments: user,
                          );
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: ModernFAB(
        label: "Add User",
        icon: Icons.person_add_rounded,
        onPressed: () {
          Navigator.pushNamed(
            context,
            AppRoutes.addUser,
            arguments: {'agentType': 'Office'},
          );
        },
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}
