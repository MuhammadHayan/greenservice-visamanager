import 'package:flutter/material.dart';

class CustomDropdownField<T> extends StatelessWidget {
  final String label;
  final ValueNotifier<T?> controller;
  final List<DropdownMenuItem<T>> items;

  const CustomDropdownField({
    super.key,
    required this.label,
    required this.controller,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return FormField<T>(
      validator: (_) => controller.value == null ? 'Select $label' : null,
      builder: (fieldState) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ValueListenableBuilder<T?>(
              valueListenable: controller,
              builder: (_, value, _) {
                return DropdownButtonFormField<T>(
                  decoration: InputDecoration(labelText: label),
                  initialValue: value,
                  items: items,
                  onChanged: (val) {
                    controller.value = val;
                    fieldState.validate(); // re-validate on change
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
