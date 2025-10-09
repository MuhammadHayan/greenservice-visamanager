import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:visamanager/core/config/app_responsive.dart';
import 'package:visamanager/core/widgets/custom_button.dart';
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

  // We will not call setState anywhere. Loading is controlled from ViewModel.
  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _onSave(BuildContext context) async {
    final vm = context.read<AgentsViewModel>();
    if (!_formKey.currentState!.validate()) return;
    try {
      await vm.addAgent(_nameController.text.trim());
      ToastUtils.showSnackbar(
        context: context,
        message: 'Agent added',
        backgroundColor: Colors.green,
      );
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      ToastUtils.showSnackbar(
        context: context,
        message: 'Failed to add agent',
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
          body: Center(
            child: Container(
              width: w * 0.92,
              margin: EdgeInsets.symmetric(vertical: h * 0.03),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    CustomTextField(
                      controller: _nameController,
                      hintText: 'Agent name',
                      icon: Icons.folder,
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    SizedBox(height: h * 0.03),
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
