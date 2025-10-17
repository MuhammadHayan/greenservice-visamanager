import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:visamanager/core/config/app_responsive.dart';
import 'package:visamanager/core/widgets/custom_appbar.dart';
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

  // Controllers
  final _name = TextEditingController();
  final _fatherName = TextEditingController();
  final _passport = TextEditingController();
  final _cnic = TextEditingController();
  final _phone = TextEditingController();
  final _passportStatus = TextEditingController();
  final _country = TextEditingController();
  final _paidFee = TextEditingController();
  final _remainingFee = TextEditingController();
  final _caseStatus = TextEditingController();

  // Value Notifiers
  final ValueNotifier<DateTime?> _passportExpiry = ValueNotifier(null);
  final ValueNotifier<DateTime?> _cnicExpiry = ValueNotifier(null);
  final ValueNotifier<DateTime?> _caseStatusDate = ValueNotifier(null);
  final ValueNotifier<String?> _selectedAgentName = ValueNotifier(null);

  String? _agentType;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is Map && args['agentType'] != null) {
        setState(() {
          _agentType = args['agentType'] as String;
        });
      }
      context.read<AgentsViewModel>().fetchAgents();
    });
  }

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
    _selectedAgentName.dispose();
    _caseStatus.dispose();
    _caseStatusDate.dispose();
    super.dispose();
  }

  Future<void> _onSave(BuildContext ctx) async {
    if (!_formKey.currentState!.validate()) return;

    final usersVm = ctx.read<UsersViewModel>();

    // 🟩 If Office user, assign Office; otherwise selected agent name
    final agentName = _agentType == "Office"
        ? "Office"
        : _selectedAgentName.value ?? "Unknown";

    final model = UserModel(
      id: '',
      name: _name.text.trim(),
      fatherName: _fatherName.text.trim(),
      passportNumber: _passport.text.trim(),
      passportExpiryDate: _passportExpiry.value!,
      cnicNumber: _cnic.text.trim(),
      cnicExpiryDate: _cnicExpiry.value!,
      agentId: agentName, // 🔹 Now storing agent NAME instead of ID
      phone: _phone.text.trim(),
      paidFee: double.tryParse(_paidFee.text.trim()) ?? 0,
      remainingFee: double.tryParse(_remainingFee.text.trim()) ?? 0,
      passportStatus: _passportStatus.text.trim(),
      country: _country.text.trim(),
      caseStatus: _caseStatus.text.trim(),
      caseStatusDate: _caseStatusDate.value!,
    );

    try {
      await usersVm.addUser(model);
      if (!mounted) return;
      ToastUtils.showSnackbar(
        context: context,
        message: 'User added successfully',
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

    final filteredAgents = agentsVm.agents
        .where((a) => a.type == _agentType)
        .toList();

    final fieldWidth = (w * 0.86) / 2;

    return Scaffold(
      appBar: const CustomAppBar(
        showBackButton: true,
        title: "Add User",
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
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                ),
                SizedBox(
                  width: fieldWidth,
                  child: CustomTextField(
                    controller: _fatherName,
                    hintText: 'Father Name',
                    icon: Icons.person_outline,
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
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
                        return 'Enter 10-digit number';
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
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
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
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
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
                    hintText: 'Passport Status',
                    icon: Icons.assignment_turned_in,
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                ),
                SizedBox(
                  width: fieldWidth,
                  child: CustomTextField(
                    controller: _country,
                    hintText: 'Country',
                    icon: Icons.flag,
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                ),
                SizedBox(
                  width: fieldWidth,
                  child: CustomTextField(
                    controller: _paidFee,
                    hintText: 'Paid Fee',
                    icon: Icons.payments,
                    keyboardType: TextInputType.number,
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'Required';
                      final value = double.tryParse(v);
                      if (value == null || value < 0) return 'Invalid amount';
                      return null;
                    },
                  ),
                ),
                SizedBox(
                  width: fieldWidth,
                  child: CustomTextField(
                    controller: _remainingFee,
                    hintText: 'Remaining Fee',
                    icon: Icons.request_page,
                    keyboardType: TextInputType.number,
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'Required';
                      final value = double.tryParse(v);
                      if (value == null || value < 0) return 'Invalid amount';
                      return null;
                    },
                  ),
                ),
                SizedBox(
                  width: fieldWidth,
                  child: CustomTextField(
                    controller: _caseStatus,
                    hintText: 'Case Status',
                    icon: Icons.work_history_rounded,
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                ),
                SizedBox(
                  width: fieldWidth,
                  child: CustomDatePickerField(
                    label: 'Receiving date',
                    controller: _caseStatusDate,
                    icon: Icons.calendar_today_rounded,
                  ),
                ),

                // 🟦 Show dropdown only if NOT Office
                if (_agentType != "Office")
                  SizedBox(
                    width: w,
                    child: CustomDropdownField<String>(
                      label: 'Assign ${_agentType ?? "Agent"}',
                      controller: _selectedAgentName,
                      items: filteredAgents
                          .map(
                            (a) => DropdownMenuItem<String>(
                              value: a.name, // 🔹 store name
                              child: Text(a.name),
                            ),
                          )
                          .toList(),
                    ),
                  ),

                Center(
                  child: Consumer<UsersViewModel>(
                    builder: (context, usersVm, _) {
                      return SizedBox(
                        width: w,
                        child: CustomButton(
                          text: 'Save User',
                          icon: Icons.save_rounded,
                          isLoading: usersVm.isLoading,
                          onPressed: () => _onSave(context),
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
