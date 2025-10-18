import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:visamanager/core/config/app_colors.dart';
import 'package:visamanager/core/config/app_responsive.dart';
import 'package:visamanager/core/widgets/custom_appbar.dart';
import 'package:visamanager/core/widgets/custom_button.dart';
import 'package:visamanager/core/widgets/custom_dropdown_button.dart';
import 'package:visamanager/core/widgets/custom_textfield.dart';
import 'package:visamanager/features/agents/viewmodel/agents_viewmodel.dart';
import 'package:animate_do/animate_do.dart'; // ✅ for subtle animations

class AddAgentScreen extends StatefulWidget {
  const AddAgentScreen({super.key});

  @override
  State<AddAgentScreen> createState() => _AddAgentScreenState();
}

class _AddAgentScreenState extends State<AddAgentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final ValueNotifier<String?> _agentTypeController = ValueNotifier<String?>(
    null,
  );

  @override
  void dispose() {
    _nameController.dispose();
    _agentTypeController.dispose();
    super.dispose();
  }

  Future<void> _onSave(BuildContext context) async {
    final vm = context.read<AgentsViewModel>();

    if (!_formKey.currentState!.validate()) return;

    // Store everything you need from context BEFORE the await
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    try {
      await vm.addAgent(
        _nameController.text.trim(),
        agentType: _agentTypeController.value,
      );

      // Use messenger & navigator safely after await
      messenger.showSnackBar(
        SnackBar(
          content: const Text('Agent added successfully'),
          backgroundColor: Colors.green,
        ),
      );

      navigator.pop();
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: const Text('Failed to add agent. Please try again.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = Responsive.screenWidth(context);
    final h = Responsive.screenHeight(context);

    return Consumer<AgentsViewModel>(
      builder: (context, vm, _) {
        return Scaffold(
          appBar: const CustomAppBar(
            showBackButton: true,
            title: "Add Agent",
            showLogo: false,
            showLogout: false,
          ),
          body: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: w * 0.05,
                vertical: h * 0.02,
              ),
              child: FadeInUp(
                duration: const Duration(milliseconds: 600),
                child: Container(
                  padding: EdgeInsets.all(w * 0.05),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // 🔹 Header
                        Text(
                          "Add New Agent",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: Responsive.isMobile(context) ? 22 : 26,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryColor,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "Enter agent details below to add a new agent.",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: Responsive.isMobile(context) ? 13 : 14,
                            color: Colors.grey[600],
                          ),
                        ),
                        SizedBox(height: h * 0.03),

                        // 🔹 Agent Name
                        CustomTextField(
                          controller: _nameController,
                          hintText: 'Agent Name',
                          icon: Icons.person_outline,
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Required'
                              : null,
                        ),
                        SizedBox(height: h * 0.025),

                        // 🔹 Agent Type
                        CustomDropdownField<String>(
                          label: 'Agent Type',
                          controller: _agentTypeController,
                          icon: Icons.work_outline,
                          items: const [
                            DropdownMenuItem(
                              value: 'Partner Agent',
                              child: Text('Partner Agent'),
                            ),
                            DropdownMenuItem(
                              value: 'Sub Agent',
                              child: Text('Sub Agent'),
                            ),
                          ],
                        ),
                        SizedBox(height: h * 0.04),

                        // 🔹 Save Button
                        CustomButton(
                          text: 'Save Agent',
                          icon: Icons.save,
                          isLoading: vm.isLoading,
                          onPressed: () => _onSave(context),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
