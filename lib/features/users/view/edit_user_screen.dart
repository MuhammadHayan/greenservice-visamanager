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
  final UserModel user;
  const UpdateUserScreen({super.key, required this.user});

  @override
  State<UpdateUserScreen> createState() => _UpdateUserScreenState();
}

class _UpdateUserScreenState extends State<UpdateUserScreen> {
  final _formKey = GlobalKey<FormState>();

  late final _name = TextEditingController(text: widget.user.name);
  late final _fatherName = TextEditingController(text: widget.user.fatherName);
  late final _passport = TextEditingController(
    text: widget.user.passportNumber,
  );
  late final _cnic = TextEditingController(text: widget.user.cnicNumber);
  late final _phone = TextEditingController(text: widget.user.phone);
  late final _passportStatus = TextEditingController(
    text: widget.user.passportStatus,
  );
  late final _country = TextEditingController(text: widget.user.country);
  late final _paidFee = TextEditingController(
    text: widget.user.paidFee.toString(),
  );
  late final _remainingFee = TextEditingController(
    text: widget.user.remainingFee.toString(),
  );

  late final ValueNotifier<DateTime?> _passportExpiry = ValueNotifier(
    widget.user.passportExpiryDate,
  );
  late final ValueNotifier<DateTime?> _cnicExpiry = ValueNotifier(
    widget.user.cnicExpiryDate,
  );
  late final ValueNotifier<String?> _selectedAgentId = ValueNotifier(
    widget.user.agentId,
  );

  @override
  void dispose() {
    _name.dispose();
    _fatherName.dispose();
    _passport.dispose();
    _cnic.dispose();
    _phone.dispose();
    _passportStatus.dispose();
    _country.dispose();
    _paidFee.dispose();
    _remainingFee.dispose();
    _passportExpiry.dispose();
    _cnicExpiry.dispose();
    _selectedAgentId.dispose();
    super.dispose();
  }

  Future<void> _onUpdate(BuildContext context) async {
    if (!_formKey.currentState!.validate()) return;

    final userVm = context.read<UsersViewModel>();

    final updatedUser = widget.user.copyWith(
      name: _name.text.trim(),
      fatherName: _fatherName.text.trim(),
      passportNumber: _passport.text.trim(),
      passportExpiryDate: _passportExpiry.value!,
      cnicNumber: _cnic.text.trim(),
      cnicExpiryDate: _cnicExpiry.value!,
      agentId: _selectedAgentId.value!,
      phone: _phone.text.trim(),
      paidFee: double.tryParse(_paidFee.text.trim()) ?? 0,
      remainingFee: double.tryParse(_remainingFee.text.trim()) ?? 0,
      passportStatus: _passportStatus.text.trim(),
      country: _country.text.trim(),
    );

    try {
      await userVm.updateUser(updatedUser);
      if (!mounted) return;
      ToastUtils.showSnackbar(
        context: context,
        message: "User updated successfully",
        backgroundColor: Colors.green,
      );
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      ToastUtils.showSnackbar(
        context: context,
        message: "Failed to update user",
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
        title: const Text("Update User"),
        centerTitle: true,
        forceMaterialTransparency: true,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: w * 0.05, vertical: h * 0.03),
        child: Container(
          width: w * 0.95,
          padding: EdgeInsets.all(w * 0.04),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(25),
          ),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                CustomTextField(
                  controller: _name,
                  hintText: 'Name',
                  icon: Icons.person,
                  validator: (v) => v!.isEmpty ? 'Required' : null,
                ),
                SizedBox(height: h * 0.015),

                CustomTextField(
                  controller: _fatherName,
                  hintText: 'Father Name',
                  icon: Icons.person_outline,
                  validator: (v) => v!.isEmpty ? 'Required' : null,
                ),
                SizedBox(height: h * 0.015),

                PhoneTextField(
                  controller: _phone,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'Phone number required';
                    } else if (!RegExp(r'^[0-9]{10}$').hasMatch(v.trim())) {
                      return 'Enter valid 10-digit phone';
                    }
                    return null;
                  },
                ),
                SizedBox(height: h * 0.015),

                CustomTextField(
                  controller: _cnic,
                  hintText: 'CNIC Number',
                  icon: Icons.badge,
                  keyboardType: TextInputType.number,
                  validator: (v) => v!.isEmpty ? 'Required' : null,
                ),
                CustomDatePickerField(
                  label: 'CNIC Expiry',
                  controller: _cnicExpiry,
                  icon: Icons.event,
                ),
                SizedBox(height: h * 0.015),

                CustomTextField(
                  controller: _passport,
                  hintText: 'Passport Number',
                  icon: Icons.credit_card,
                  validator: (v) => v!.isEmpty ? 'Required' : null,
                ),
                CustomDatePickerField(
                  label: 'Passport Expiry',
                  controller: _passportExpiry,
                  icon: Icons.event,
                ),
                SizedBox(height: h * 0.015),

                CustomTextField(
                  controller: _passportStatus,
                  hintText: 'Passport Status',
                  icon: Icons.assignment_turned_in,
                  validator: (v) => v!.isEmpty ? 'Required' : null,
                ),
                SizedBox(height: h * 0.015),

                CustomTextField(
                  controller: _country,
                  hintText: 'Country',
                  icon: Icons.flag,
                  validator: (v) => v!.isEmpty ? 'Required' : null,
                ),
                SizedBox(height: h * 0.015),

                CustomTextField(
                  controller: _paidFee,
                  hintText: 'Paid Fee',
                  icon: Icons.payments,
                  keyboardType: TextInputType.number,
                  validator: (v) => v!.isEmpty
                      ? 'Required'
                      : (double.tryParse(v) == null ? 'Invalid number' : null),
                ),
                SizedBox(height: h * 0.015),

                CustomTextField(
                  controller: _remainingFee,
                  hintText: 'Remaining Fee',
                  icon: Icons.request_page,
                  keyboardType: TextInputType.number,
                  validator: (v) => v!.isEmpty
                      ? 'Required'
                      : (double.tryParse(v) == null ? 'Invalid number' : null),
                ),
                SizedBox(height: h * 0.015),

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
                  builder: (_, usersVm, _) {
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
