import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:visamanager/core/config/app_colors.dart';
import 'package:visamanager/core/config/app_responsive.dart';
import 'package:visamanager/core/widgets/custom_appbar.dart';
import 'package:visamanager/core/widgets/custom_dialouge.dart';
import 'package:visamanager/core/widgets/custom_fabbutton.dart';
import 'package:visamanager/core/widgets/custom_searchbar.dart';
import 'package:visamanager/features/agents/viewmodel/agents_viewmodel.dart';

class AgentsScreen extends StatefulWidget {
  const AgentsScreen({super.key});

  @override
  State<AgentsScreen> createState() => _AgentsScreenState();
}

class _AgentsScreenState extends State<AgentsScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _showDeleteDialog(BuildContext context, String agentId) async {
    await showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Delete Agent',
      barrierColor: Colors.black.withValues(alpha: 0.4),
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
              // Capture what you need from context before the await
              final messenger = ScaffoldMessenger.of(context);
              // final navigator = Navigator.of(context);
              final vm = context.read<AgentsViewModel>();

              // Now run the async operation
              await vm.deleteAgent(agentId);

              // Use stored messenger and navigator safely
              //navigator.pop();
              messenger.showSnackBar(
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
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AgentsViewModel>();
    final width = Responsive.screenWidth(context);
    final fontSize = Responsive.isMobile(context) ? 14.0 : 16.0;

    return Scaffold(
      appBar: const CustomAppBar(title: "Agents"),
      backgroundColor: AppColors.scaffoldcolor,
      body: Column(
        children: [
          ReusableSearchBar(
            controller: _searchController,
            primaryColor: AppColors.primaryColor,
            onChanged: provider.updateSearchQuery,
          ),
          Expanded(
            child: provider.isLoading
                ? Center(
                    child: CircularProgressIndicator(
                      color: AppColors.primaryColor,
                    ),
                  )
                : provider.agents.isEmpty
                ? const Center(
                    child: Text(
                      "No agents found.",
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  )
                : ListView.builder(
                    padding: EdgeInsets.symmetric(horizontal: width * 0.04),
                    itemCount: provider.agents.length,
                    itemBuilder: (context, index) {
                      final agent = provider.agents[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 6),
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
                            agent.name,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: fontSize + 1,
                              color: Colors.black87,
                            ),
                          ),
                          subtitle: Text(
                            agent.type,
                            style: TextStyle(
                              color: Colors.grey[700],
                              fontSize: fontSize - 1,
                            ),
                          ),
                          trailing: IconButton(
                            icon: const Icon(
                              Icons.delete_outline,
                              color: Colors.redAccent,
                            ),
                            onPressed: () =>
                                _showDeleteDialog(context, agent.id),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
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
