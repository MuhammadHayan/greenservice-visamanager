import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:visamanager/core/config/app_responsive.dart';
import 'package:visamanager/core/widgets/custom_button.dart';
import 'package:visamanager/core/widgets/custom_dropdown_button.dart';
import 'package:visamanager/core/widgets/custom_snackbar.dart';
import 'package:visamanager/core/widgets/custom_textfield.dart';
import 'package:visamanager/features/agents/viewmodel/agents_viewmodel.dart';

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

    try {
      await vm.addAgent(
        _nameController.text.trim(),
        agentType: _agentTypeController.value,
      );

      ToastUtils.showSnackbar(
        context: context,
        message: 'Agent added successfully',
        backgroundColor: Colors.green,
      );

      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      ToastUtils.showSnackbar(
        context: context,
        message: 'Failed to add agent. Please try again.',
        backgroundColor: Colors.red,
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
          appBar: AppBar(title: const Text('Add Agent'), centerTitle: true),
          body: SingleChildScrollView(
            child: Container(
              width: w * 0.92,
              margin: EdgeInsets.symmetric(
                vertical: h * 0.03,
                horizontal: w * 0.08,
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CustomTextField(
                      controller: _nameController,
                      hintText: 'Agent name',
                      icon: Icons.folder,
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    SizedBox(height: h * 0.02),
                    CustomDropdownField<String>(
                      label: 'Agent Type',
                      controller: _agentTypeController,
                      icon: Icons.people_alt_outlined,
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

                    SizedBox(height: h * 0.02),
                    CustomButton(
                      text: 'Save',
                      isLoading: vm.isLoading,
                      onPressed: () => _onSave(context),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
