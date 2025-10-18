import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:visamanager/core/config/app_responsive.dart';
import 'package:visamanager/core/widgets/custom_appbar.dart';
import 'package:visamanager/core/widgets/custom_button.dart';
import 'package:visamanager/core/widgets/custom_datepicker.dart';
import 'package:visamanager/core/widgets/custom_dropdown_button.dart';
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
  late final _caseStatus = TextEditingController(text: widget.user.caseStatus);

  late final ValueNotifier<DateTime?> _passportExpiry = ValueNotifier(
    widget.user.passportExpiryDate,
  );
  late final ValueNotifier<DateTime?> _cnicExpiry = ValueNotifier(
    widget.user.cnicExpiryDate,
  );
  late final ValueNotifier<String?> _selectedAgentId = ValueNotifier(
    widget.user.agentId,
  );
  late final ValueNotifier<DateTime?> _caseStatusDate = ValueNotifier(
    widget.user.caseStatusDate,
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
    _caseStatus.dispose();
    _caseStatusDate.dispose();

    super.dispose();
  }

  Future<void> _onUpdate(BuildContext context) async {
    if (!_formKey.currentState!.validate()) return;

    // Read what you need before the async gap
    final userVm = context.read<UsersViewModel>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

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
      caseStatus: _caseStatus.text.trim(),
      caseStatusDate: _caseStatusDate.value!,
    );

    try {
      await userVm.updateUser(updatedUser);

      // Use stored references instead of context
      messenger.showSnackBar(
        SnackBar(
          content: const Text("User updated successfully"),
          backgroundColor: Colors.green,
        ),
      );
      navigator.pop();
    } catch (_) {
      messenger.showSnackBar(
        SnackBar(
          content: const Text("Failed to update user"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final agentsVm = context.watch<AgentsViewModel>();
    final w = Responsive.screenWidth(context);
    final h = Responsive.screenHeight(context);
    final fieldWidth = (w * 0.86) / 2;

    return Scaffold(
      appBar: const CustomAppBar(
        showBackButton: true,
        title: "Edit User Data",
        showLogo: false,
        showLogout: false,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: w * 0.03, vertical: h * 0.02),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(25),
          ),
          padding: EdgeInsets.symmetric(
            horizontal: w * 0.03,
            vertical: h * 0.03,
          ),
          child: Form(
            key: _formKey,
            child: Wrap(
              runSpacing: h * 0.02,
              spacing: 5,
              children: [
                SizedBox(
                  width: fieldWidth,
                  child: CustomTextField(
                    controller: _name,
                    hintText: 'Name',
                    icon: Icons.person,
                    validator: (v) => v!.isEmpty ? 'Required' : null,
                  ),
                ),
                SizedBox(
                  width: fieldWidth,
                  child: CustomTextField(
                    controller: _fatherName,
                    hintText: 'Father Name',
                    icon: Icons.person_outline,
                    validator: (v) => v!.isEmpty ? 'Required' : null,
                  ),
                ),
                SizedBox(
                  width: w,
                  child: PhoneTextField(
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
                ),
                SizedBox(
                  width: fieldWidth,
                  child: CustomTextField(
                    controller: _cnic,
                    hintText: 'CNIC Number',
                    icon: Icons.badge,
                    keyboardType: TextInputType.number,
                    validator: (v) => v!.isEmpty ? 'Required' : null,
                  ),
                ),
                SizedBox(
                  width: fieldWidth,
                  child: CustomDatePickerField(
                    label: 'CNIC Expiry',
                    controller: _cnicExpiry,
                    icon: Icons.event,
                  ),
                ),
                SizedBox(
                  width: fieldWidth,
                  child: CustomTextField(
                    controller: _passport,
                    hintText: 'Passport Number',
                    icon: Icons.credit_card,
                    validator: (v) => v!.isEmpty ? 'Required' : null,
                  ),
                ),
                SizedBox(
                  width: fieldWidth,
                  child: CustomDatePickerField(
                    label: 'Passport Expiry',
                    controller: _passportExpiry,
                    icon: Icons.event,
                  ),
                ),
                SizedBox(
                  width: fieldWidth,
                  child: CustomTextField(
                    controller: _passportStatus,
                    hintText: 'Passport Status (Pending / Issued)',
                    icon: Icons.assignment_turned_in,
                    validator: (v) => v!.isEmpty ? 'Required' : null,
                  ),
                ),
                SizedBox(
                  width: fieldWidth,
                  child: CustomTextField(
                    controller: _country,
                    hintText: 'Country',
                    icon: Icons.flag,
                    validator: (v) => v!.isEmpty ? 'Required' : null,
                  ),
                ),
                SizedBox(
                  width: fieldWidth,
                  child: CustomTextField(
                    controller: _paidFee,
                    hintText: 'Paid Fee',
                    icon: Icons.payments,
                    keyboardType: TextInputType.number,
                    validator: (v) => v!.isEmpty
                        ? 'Required'
                        : (double.tryParse(v) == null
                              ? 'Invalid number'
                              : null),
                  ),
                ),
                SizedBox(
                  width: fieldWidth,
                  child: CustomTextField(
                    controller: _remainingFee,
                    hintText: 'Remaining Fee',
                    icon: Icons.request_page,
                    keyboardType: TextInputType.number,
                    validator: (v) => v!.isEmpty
                        ? 'Required'
                        : (double.tryParse(v) == null
                              ? 'Invalid number'
                              : null),
                  ),
                ),
                SizedBox(
                  width: fieldWidth,
                  child: CustomTextField(
                    controller: _caseStatus,
                    hintText: 'Case Status (e.g. Processing, Approved)',
                    icon: Icons.work_history_rounded,
                    validator: (v) => v!.isEmpty ? 'Required' : null,
                  ),
                ),
                SizedBox(
                  width: fieldWidth,
                  child: CustomDatePickerField(
                    label: 'Case Status Date',
                    controller: _caseStatusDate,
                    icon: Icons.calendar_today_rounded,
                  ),
                ),

                SizedBox(
                  width: w,
                  child: CustomDropdownField<String>(
                    label: 'Assigned Agent',
                    controller: _selectedAgentId,
                    items: agentsVm.agents
                        .map(
                          (a) => DropdownMenuItem(
                            value: a.name,
                            child: Text(a.name),
                          ),
                        )
                        .toList(),
                  ),
                ),
                Center(
                  child: Consumer<UsersViewModel>(
                    builder: (_, usersVm, _) {
                      return SizedBox(
                        width: w,
                        child: CustomButton(
                          text: 'Update User',
                          icon: Icons.update,
                          isLoading: usersVm.isLoading,
                          onPressed: () => _onUpdate(context),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
