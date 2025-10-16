import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:visamanager/core/config/app_colors.dart';
import 'package:visamanager/core/widgets/custom_appbar.dart';
import 'package:visamanager/core/widgets/custom_dialouge.dart';
import 'package:visamanager/core/widgets/custom_fabbutton.dart';

class AgentsScreen extends StatelessWidget {
  const AgentsScreen({super.key});

  Future<void> _showDeleteDialog(BuildContext context, String agentId) async {
    await showGeneralDialog<bool>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Delete Agent',
      barrierColor: Colors.black.withValues(
        alpha: 0.4,
      ), // subtle background dim
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (_, _, _) => const SizedBox.shrink(),
      transitionBuilder: (context, animation, _, _) {
        final fade = CurvedAnimation(
          parent: animation,
          curve: Curves.easeInOut,
        );
        return FadeTransition(
          opacity: fade,
          child: CustomDialog(
            title: "Delete Agent?",
            message: "Do you really want to delete this agent?",
            confirmText: "Yes, Delete",
            cancelText: "Cancel",
            confirmColor: Colors.redAccent,
            icon: Icons.delete_forever_rounded,
            onConfirm: () async {
              // Close dialog first
              Navigator.of(context).pop();

              // Delete the agent
              await FirebaseFirestore.instance
                  .collection("agents")
                  .doc(agentId)
                  .delete();

              // Show confirmation snackbar
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text("Agent deleted successfully"),
                    backgroundColor: Colors.redAccent,
                    behavior: SnackBarBehavior.floating,
                    margin: const EdgeInsets.all(16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                );
              }
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldcolor,
      appBar: const CustomAppBar(title: "Agents"),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection("agents").snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return Center(
              child: CircularProgressIndicator(color: AppColors.primaryColor),
            );
          }

          final agents = snapshot.data!.docs;

          if (agents.isEmpty) {
            return const Center(
              child: Text(
                "No agents added yet.",
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: agents.length,
            itemBuilder: (context, index) {
              final agent = agents[index];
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
                    radius: 22,
                    backgroundColor: AppColors.primaryColor.withValues(
                      alpha: 0.4,
                    ),
                    child: Text(
                      "${index + 1}",
                      style: TextStyle(
                        color: AppColors.primaryColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  title: Text(
                    agent["name"],
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryColor,
                    ),
                  ),
                  subtitle: Text(
                    agent["type"],
                    style: const TextStyle(color: Colors.grey),
                  ),
                  trailing: IconButton(
                    icon: const Icon(
                      Icons.delete_outline,
                      color: Colors.redAccent,
                    ),
                    onPressed: () => _showDeleteDialog(context, agent.id),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: ModernFAB(
        label: "Add Agent",
        icon: Icons.person_add_rounded,
        onPressed: () => Navigator.pushNamed(context, "/addAgent"),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}
