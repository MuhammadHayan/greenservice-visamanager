import 'package:cloud_firestore/cloud_firestore.dart';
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

class UpdateUserScreen extends StatefulWidget {
  final String userId;
  final Map<String, dynamic> userData;

  const UpdateUserScreen({
    super.key,
    required this.userId,
    required this.userData,
  });

  @override
  State<UpdateUserScreen> createState() => _UpdateUserScreenState();
}

class _UpdateUserScreenState extends State<UpdateUserScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _fatherName;
  late final TextEditingController _passport;
  late final TextEditingController _cnic;

  late final ValueNotifier<DateTime?> _passportExpiry;
  late final ValueNotifier<DateTime?> _cnicExpiry;
  late final ValueNotifier<String?> _selectedAgentId;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.userData["name"] ?? "");
    _fatherName = TextEditingController(
      text: widget.userData["fatherName"] ?? "",
    );
    _passport = TextEditingController(
      text: widget.userData["passportNumber"] ?? "",
    );
    _cnic = TextEditingController(text: widget.userData["cnicNumber"] ?? "");

    // ✅ Safely parse passport expiry
    final passportRaw = widget.userData["passportExpiryDate"];
    _passportExpiry = ValueNotifier<DateTime?>(
      passportRaw is Timestamp
          ? passportRaw.toDate()
          : passportRaw is DateTime
          ? passportRaw
          : null,
    );

    // ✅ Safely parse cnic expiry
    final cnicRaw = widget.userData["cnicExpiryDate"];
    _cnicExpiry = ValueNotifier<DateTime?>(
      cnicRaw is Timestamp
          ? cnicRaw.toDate()
          : cnicRaw is DateTime
          ? cnicRaw
          : null,
    );

    _selectedAgentId = ValueNotifier<String?>(
      widget.userData["agentId"]?.toString(),
    );
  }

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

  Future<void> _onUpdate(BuildContext ctx) async {
    if (!_formKey.currentState!.validate()) return;

    final usersVm = ctx.read<UsersViewModel>();

    final model = UserModel(
      id: widget.userId,
      name: _name.text.trim(),
      fatherName: _fatherName.text.trim(),
      passportNumber: _passport.text.trim(),
      passportExpiryDate: _passportExpiry.value!,
      cnicNumber: _cnic.text.trim(),
      cnicExpiryDate: _cnicExpiry.value!,
      agentId: _selectedAgentId.value!,
    );

    try {
      await usersVm.updateUser(model);
      if (!mounted) return;
      ToastUtils.showSnackbar(
        context: context,
        message: 'User updated',
        backgroundColor: Colors.green,
      );
      Navigator.of(context).pop();
    } catch (_) {
      if (!mounted) return;
      ToastUtils.showSnackbar(
        context: context,
        message: 'Failed to update user',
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
        title: const Text('Edit User Data'),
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

                /// Passport expiry reusable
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

                /// CNIC expiry reusable
                CustomDatePickerField(
                  label: 'CNIC expiry',
                  controller: _cnicExpiry,
                  icon: Icons.event,
                ),
                SizedBox(height: h * 0.015),

                /// Agent dropdown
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
                      text: 'Update User',
                      isLoading: usersVm.isLoading,
                      onPressed: () => _onUpdate(context),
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
