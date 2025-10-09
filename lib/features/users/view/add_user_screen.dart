import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:visamanager/core/config/app_responsive.dart';
import 'package:visamanager/core/widgets/custom_button.dart';
import 'package:visamanager/core/widgets/custom_datepicker.dart';
import 'package:visamanager/core/widgets/custom_dropdown_button.dart';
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

  final ValueNotifier<DateTime?> _passportExpiry = ValueNotifier(null);
  final ValueNotifier<DateTime?> _cnicExpiry = ValueNotifier(null);
  final ValueNotifier<String?> _selectedAgentId = ValueNotifier(null);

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

  Future<void> _onSave(BuildContext ctx) async {
    final usersVm = ctx.read<UsersViewModel>();
    if (!_formKey.currentState!.validate()) return;

    final model = UserModel(
      id: '',
      name: _name.text.trim(),
      fatherName: _fatherName.text.trim(),
      passportNumber: _passport.text.trim(),
      passportExpiryDate: _passportExpiry.value!,
      cnicNumber: _cnic.text.trim(),
      cnicExpiryDate: _cnicExpiry.value!,
      agentId: _selectedAgentId.value!,
    );

    try {
      await usersVm.addUser(model);
      if (!mounted) return;
      ToastUtils.showSnackbar(
        context: context,
        message: 'User added',
        backgroundColor: Colors.green,
      );
      Navigator.of(context).pop();
    } catch (_) {
      if (!mounted) return;
      ToastUtils.showSnackbar(
        context: context,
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
      appBar: AppBar(
        title: const Text('Add User'),
        centerTitle: true,
        forceMaterialTransparency: true,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: w * 0.05, vertical: h * 0.03),
        child: Container(
          width: w * 0.95,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(25),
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

                /// Passport expiry reusable with validation
                CustomDatePickerField(
                  label: 'Passport expiry',
                  controller: _passportExpiry,
                  icon: Icons.event,
                ),
                SizedBox(height: h * 0.015),

                CustomTextField(
                  controller: _cnic,
                  hintText: 'CNIC Number',
                  icon: Icons.badge,
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                  keyboardType: TextInputType.number,
                ),

                /// CNIC expiry reusable with validation
                CustomDatePickerField(
                  label: 'CNIC expiry',
                  controller: _cnicExpiry,
                  icon: Icons.event,
                ),
                SizedBox(height: h * 0.015),

                /// Agent dropdown reusable with validation
                CustomDropdownField<String>(
                  label: 'Assign Agent',
                  controller: _selectedAgentId,
                  items: agentsVm.agents
                      .map(
                        (a) =>
                            DropdownMenuItem(value: a.id, child: Text(a.name)),
                      )
                      .toList(),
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
    );
  }
}
