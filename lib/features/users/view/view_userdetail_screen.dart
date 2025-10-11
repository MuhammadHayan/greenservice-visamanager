import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:visamanager/core/config/app_colors.dart';
import 'package:visamanager/core/config/app_responsive.dart';
import 'package:visamanager/core/config/app_routes.dart';
import 'package:visamanager/core/widgets/custom_snackbar.dart';
import 'package:visamanager/features/agents/viewmodel/agents_viewmodel.dart';
import 'package:visamanager/features/agents/model/agent_model.dart';
import 'package:visamanager/features/users/model/user_model.dart';

class ViewUserDetailScreen extends StatelessWidget {
  final UserModel user;

  const ViewUserDetailScreen({super.key, required this.user});
  factory ViewUserDetailScreen.fromModel(UserModel user) {
    return ViewUserDetailScreen(user: user);
  }

  String _formatDate(DateTime date) => DateFormat('dd-MM-yyyy').format(date);

  /// ✅ Delete user confirmation
  Future<void> _deleteUser(BuildContext context) async {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text("Delete User?"),
        content: Text(
          "Are you sure you want to delete ${user.name}? This cannot be undone.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text("Cancel", style: TextStyle(color: Colors.black)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(dialogCtx);
              try {
                await FirebaseFirestore.instance
                    .collection("users")
                    .doc(user.id)
                    .delete();

                if (context.mounted) {
                  ToastUtils.showSnackbar(
                    context: context,
                    message: "${user.name} deleted successfully",
                    backgroundColor: Colors.red,
                  );
                  Navigator.pop(context);
                }
              } catch (e) {
                if (context.mounted) {
                  ToastUtils.showSnackbar(
                    context: context,
                    message: "Failed to delete user: $e",
                    backgroundColor: Colors.red,
                  );
                }
              }
            },
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final agentsVm = context.watch<AgentsViewModel>();
    final agentName = agentsVm.agents
        .firstWhere(
          (a) => a.id == user.agentId,
          orElse: () => AgentModel(id: "", name: "Unknown", type: ''),
        )
        .name;

    final double fontSize = Responsive.isMobile(context) ? 14.0 : 16.0;

    return Scaffold(
      appBar: AppBar(title: const Text("User Details"), centerTitle: true),
      body: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: Responsive.screenWidth(context) * 0.05,
          vertical: Responsive.screenHeight(context) * 0.03,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ✅ Header
            ListTile(
              leading: CircleAvatar(
                backgroundColor: AppColors.primaryColor,
                child: const Icon(Icons.person, color: Colors.white),
              ),
              title: Text(
                user.name,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: Responsive.isMobile(context) ? 18 : 22,
                ),
              ),
              subtitle: Text(
                user.passportNumber,
                style: TextStyle(
                  fontSize: Responsive.isMobile(context) ? 12 : 14,
                  color: Colors.grey[700],
                ),
              ),
            ),

            // ✅ User details (same style, more fields)
            UserDetailsCard(
              label: "Father's Name",
              value: user.fatherName,
              fontSize: fontSize,
            ),
            UserDetailsCard(
              label: "Phone",
              value: user.phone,
              fontSize: fontSize,
            ),
            UserDetailsCard(
              label: "CNIC Number",
              value: user.cnicNumber,
              fontSize: fontSize,
            ),
            UserDetailsCard(
              label: "CNIC Expiry",
              value: _formatDate(user.cnicExpiryDate),
              fontSize: fontSize,
            ),
            UserDetailsCard(
              label: "Passport Number",
              value: user.passportNumber,
              fontSize: fontSize,
            ),
            UserDetailsCard(
              label: "Passport Expiry",
              value: _formatDate(user.passportExpiryDate),
              fontSize: fontSize,
            ),
            UserDetailsCard(
              label: "Passport Status",
              value: user.passportStatus,
              fontSize: fontSize,
            ),
            UserDetailsCard(
              label: "Country",
              value: user.country,
              fontSize: fontSize,
            ),
            UserDetailsCard(
              label: "Paid Fee",
              value: user.paidFee.toStringAsFixed(2),
              fontSize: fontSize,
            ),
            UserDetailsCard(
              label: "Remaining Fee",
              value: user.remainingFee.toStringAsFixed(2),
              fontSize: fontSize,
            ),
            UserDetailsCard(
              label: "Agent",
              value: agentName,
              fontSize: fontSize,
            ),

            const Spacer(),

            // ✅ Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  icon: const Icon(Icons.edit),
                  label: const Text("Edit"),
                  onPressed: () {
                    Navigator.pushNamed(
                      context,
                      AppRoutes.editUser,
                      arguments: user,
                    );
                  },
                ),
                ElevatedButton.icon(
                  icon: const Icon(Icons.delete),
                  label: const Text("Delete"),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                  onPressed: () => _deleteUser(context),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// 🔹 Reusable info display widget (unchanged)
class UserDetailsCard extends StatelessWidget {
  final String label;
  final String value;
  final double fontSize;

  const UserDetailsCard({
    super.key,
    required this.label,
    required this.value,
    required this.fontSize,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: Responsive.screenHeight(context) * 0.01,
      ),
      child: Text(
        "$label: $value",
        style: TextStyle(fontSize: fontSize, color: Colors.black87),
      ),
    );
  }
}
