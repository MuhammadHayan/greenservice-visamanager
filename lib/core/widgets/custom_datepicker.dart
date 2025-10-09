import 'package:flutter/material.dart';
import 'package:visamanager/core/config/app_responsive.dart';

class CustomDatePickerField extends StatelessWidget {
  final String label;
  final ValueNotifier<DateTime?> controller;
  final IconData icon;

  const CustomDatePickerField({
    super.key,
    required this.label,
    required this.controller,
    this.icon = Icons.event,
  });

  Future<void> _pickDate(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
    );
    if (picked != null) controller.value = picked;
  }

  @override
  Widget build(BuildContext context) {
    final w = Responsive.screenWidth(context);

    return FormField<DateTime>(
      validator: (_) => controller.value == null ? 'Select $label' : null,
      builder: (fieldState) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ValueListenableBuilder<DateTime?>(
              valueListenable: controller,
              builder: (_, value, _) {
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(icon, size: w * 0.06),
                  title: Text(
                    value == null
                        ? 'Select $label'
                        : '$label: ${value.toLocal().toIso8601String().split('T').first}',
                  ),
                  onTap: () async {
                    await _pickDate(context);
                    fieldState.validate(); // recheck after selecting date
                  },
                );
              },
            ),
            if (fieldState.hasError)
              Padding(
                padding: const EdgeInsets.only(left: 12, top: 4),
                child: Text(
                  fieldState.errorText!,
                  style: const TextStyle(color: Colors.red, fontSize: 12),
                ),
              ),
          ],
        );
      },
    );
  }
}
