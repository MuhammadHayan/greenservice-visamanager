import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:visamanager/core/config/app_responsive.dart';
import 'package:visamanager/core/widgets/custom_button.dart';
import 'package:visamanager/core/widgets/custom_snackbar.dart';
import 'package:visamanager/core/widgets/custom_textfield.dart';
import 'package:visamanager/features/agents/viewmodel/agents_viewmodel.dart';
import 'package:visamanager/features/users/model/user_model.dart';
import 'package:visamanager/features/users/viewmodel/users_viewmodel.dart';

class AddUserScreen extends StatefulWidget {
  const AddUserScreen({super.key});

  @override
  State<AddUserScreen> createState() => _AddUserScreenState();
}

class _AddUserScreenState extends State<AddUserScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _fatherName = TextEditingController();
  final _passport = TextEditingController();
  final _cnic = TextEditingController();

  final ValueNotifier<DateTime?> _passportExpiry = ValueNotifier<DateTime?>(
    null,
  );
  final ValueNotifier<DateTime?> _cnicExpiry = ValueNotifier<DateTime?>(null);
  final ValueNotifier<String?> _selectedAgentId = ValueNotifier<String?>(null);

  @override
  void dispose() {
    _name.dispose();
    _fatherName.dispose();
    _passport.dispose();
    _cnic.dispose();
    _passportExpiry.dispose();
    _cnicExpiry.dispose();
    _selectedAgentId.dispose();
    super.dispose();
  }

  Future<void> _pickDate(
    BuildContext ctx,
    ValueNotifier<DateTime?> target,
  ) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: ctx,
      initialDate: now,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
    );
    if (picked != null) target.value = picked;
  }

  Future<void> _onSave(BuildContext ctx) async {
    final usersVm = ctx.read<UsersViewModel>();
    if (!_formKey.currentState!.validate()) return;
    final passportExpiry = _passportExpiry.value;
    final cnicExpiry = _cnicExpiry.value;
    final agentId = _selectedAgentId.value;
    if (passportExpiry == null || cnicExpiry == null || agentId == null) {
      ToastUtils.showSnackbar(
        context: ctx,
        message: 'Please fill required dates and select an agent',
        backgroundColor: Colors.red,
      );
      return;
    }

    final model = UserModel(
      id: '',
      name: _name.text.trim(),
      fatherName: _fatherName.text.trim(),
      passportNumber: _passport.text.trim(),
      passportExpiryDate: passportExpiry,
      cnicNumber: _cnic.text.trim(),
      cnicExpiryDate: cnicExpiry,
      agentId: agentId,
    );

    try {
      await usersVm.addUser(model);
      ToastUtils.showSnackbar(
        context: ctx,
        message: 'User added',
        backgroundColor: Colors.green,
      );
      if (mounted) Navigator.of(ctx).pop();
    } catch (e) {
      ToastUtils.showSnackbar(
        context: ctx,
        message: 'Failed to add user',
        backgroundColor: Colors.red,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final agentsVm = context.watch<AgentsViewModel>();
    final w = Responsive.screenWidth(context);
    final h = Responsive.screenHeight(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Add User')),
      body: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: w * 0.05,
            vertical: h * 0.03,
          ),
          child: Container(
            width: w * 0.95,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(w * 0.02),
            ),
            padding: EdgeInsets.all(w * 0.04),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  CustomTextField(
                    controller: _name,
                    hintText: 'Name',
                    icon: Icons.person,
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  SizedBox(height: h * 0.015),
                  CustomTextField(
                    controller: _fatherName,
                    hintText: 'Father Name',
                    icon: Icons.person_outline,
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  SizedBox(height: h * 0.015),
                  CustomTextField(
                    controller: _passport,
                    hintText: 'Passport Number',
                    icon: Icons.credit_card,
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  SizedBox(height: h * 0.015),

                  // Passport expiry date
                  ValueListenableBuilder<DateTime?>(
                    valueListenable: _passportExpiry,
                    builder: (_, value, __) {
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(Icons.event, size: w * 0.06),
                        title: Text(
                          value == null
                              ? 'Select passport expiry date'
                              : 'Passport expiry: ${value.toLocal().toIso8601String().split('T').first}',
                        ),
                        onTap: () => _pickDate(context, _passportExpiry),
                      );
                    },
                  ),
                  SizedBox(height: h * 0.005),

                  CustomTextField(
                    controller: _cnic,
                    hintText: 'CNIC Number',
                    icon: Icons.badge,
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                    keyboardType: TextInputType.number,
                  ),
                  SizedBox(height: h * 0.015),

                  // CNIC expiry date
                  ValueListenableBuilder<DateTime?>(
                    valueListenable: _cnicExpiry,
                    builder: (_, value, __) {
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(Icons.event, size: w * 0.06),
                        title: Text(
                          value == null
                              ? 'Select CNIC expiry date'
                              : 'CNIC expiry: ${value.toLocal().toIso8601String().split('T').first}',
                        ),
                        onTap: () => _pickDate(context, _cnicExpiry),
                      );
                    },
                  ),
                  SizedBox(height: h * 0.015),

                  // Agent dropdown
                  ValueListenableBuilder<String?>(
                    valueListenable: _selectedAgentId,
                    builder: (_, selectedId, __) {
                      return DropdownButtonFormField<String>(
                        decoration: InputDecoration(labelText: 'Assign Agent'),
                        initialValue: selectedId,
                        items: agentsVm.agents
                            .map(
                              (a) => DropdownMenuItem(
                                value: a.id,
                                child: Text(a.name),
                              ),
                            )
                            .toList(),
                        onChanged: (val) => _selectedAgentId.value = val,
                        validator: (v) =>
                            v == null || v.isEmpty ? 'Select an agent' : null,
                      );
                    },
                  ),
                  SizedBox(height: h * 0.03),

                  Consumer<UsersViewModel>(
                    builder: (context, usersVm, _) {
                      return CustomButton(
                        text: 'Save User',
                        isLoading: usersVm.isLoading,
                        onPressed: () => _onSave(context),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
