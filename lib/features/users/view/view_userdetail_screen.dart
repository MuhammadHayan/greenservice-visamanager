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

class ViewUserDetailScreen extends StatelessWidget {
  final Map<String, dynamic> userData;
  final String userId;

  const ViewUserDetailScreen({
    super.key,
    required this.userData,
    required this.userId,
  });

  /// ✅ Helper to format Firestore Timestamp into "dd-MM-yyyy"
  String _formatDate(dynamic timestamp) {
    if (timestamp == null) return "N/A";
    if (timestamp is Timestamp) {
      final dateTime = timestamp.toDate();
      return DateFormat("dd-MM-yyyy").format(dateTime);
    }
    return timestamp.toString();
  }

  Future<void> _deleteUser(BuildContext context) async {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text("Delete User?"),
        content: Text(
          "Are you sure you want to delete ${userData["name"]}? This cannot be undone.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text("Cancel", style: TextStyle(color: Colors.black)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(dialogCtx); // close dialog
              try {
                await FirebaseFirestore.instance
                    .collection("users")
                    .doc(userId)
                    .delete();

                if (context.mounted) {
                  ToastUtils.showSnackbar(
                    message: "${userData["name"]} deleted successfully",
                    backgroundColor: Colors.red,
                    context: context,
                  );
                  Navigator.pop(context); // go back after delete
                }
              } catch (e) {
                if (context.mounted) {
                  ToastUtils.showSnackbar(
                    message: "Failed to delete user: $e",
                    backgroundColor: Colors.red,
                    context: context,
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

    // ✅ Find agent name from AgentsViewModel
    final agentName = agentsVm.agents
        .firstWhere(
          (a) => a.id == (userData["agentId"] ?? ""),
          orElse: () => AgentModel(id: "", name: "Unknown"),
        )
        .name;

    double fontSize = Responsive.isMobile(context) ? 14 : 16;

    return Scaffold(
      appBar: AppBar(title: const Text("User Data"), centerTitle: true),
      body: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: Responsive.screenWidth(context) * 0.05,
          vertical: Responsive.screenHeight(context) * 0.03,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ✅ User Info Header
            ListTile(
              leading: CircleAvatar(
                backgroundColor: AppColors.primaryColor,
                child: const Icon(Icons.person, color: Colors.white),
              ),
              title: Text(
                userData["name"] ?? "N/A",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: Responsive.isMobile(context) ? 18 : 22,
                ),
              ),
              subtitle: Text(
                userData["passportNumber"] ?? "",
                style: TextStyle(
                  fontSize: Responsive.isMobile(context) ? 12 : 14,
                  color: Colors.grey[700],
                ),
              ),
            ),

            UserDetailsCard(
              label: "Father's Name",
              value: userData["fatherName"] ?? "N/A",
              fontSize: fontSize,
            ),
            UserDetailsCard(
              label: "Passport Expiry",
              value: _formatDate(userData["passportExpiryDate"]),
              fontSize: fontSize,
            ),
            UserDetailsCard(
              label: "CNIC Number",
              value: userData["cnicNumber"] ?? "N/A",
              fontSize: fontSize,
            ),
            UserDetailsCard(
              label: "CNIC Expiry",
              value: _formatDate(userData["cnicExpiryDate"]),
              fontSize: fontSize,
            ),

            // ✅ Show agent name instead of ID
            UserDetailsCard(
              label: "Agent",
              value: agentName,
              fontSize: fontSize,
            ),

            const Spacer(),

            // ✅ Edit / Delete Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  icon: const Icon(Icons.edit),
                  label: const Text("Edit"),
                  onPressed: () {
                    Navigator.pushNamed(
                      context,
                      AppRoutes.edituser,
                      arguments: {"id": userId, "data": userData},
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
            SizedBox(height: Responsive.screenHeight(context) * 0.02),
          ],
        ),
      ),
    );
  }
}

/// 🔹 Reusable widget for user details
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
