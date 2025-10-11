import 'package:flutter/material.dart';
import 'package:visamanager/core/config/app_colors.dart';
import 'package:visamanager/core/config/app_responsive.dart';
import 'package:visamanager/core/widgets/custom_textfield.dart'; // for buildAppInputDecoration()

class CustomDropdownField<T> extends StatelessWidget {
  final String label;
  final ValueNotifier<T?> controller;
  final List<DropdownMenuItem<T>> items;
  final IconData icon;
  final String? hintText;

  const CustomDropdownField({
    super.key,
    required this.label,
    required this.controller,
    required this.items,
    this.icon = Icons.arrow_drop_down_circle_outlined,
    this.hintText,
  });

  @override
  Widget build(BuildContext context) {
    final w = Responsive.screenWidth(context);
    final h = Responsive.screenHeight(context);

    return FormField<T>(
      validator: (_) => controller.value == null ? 'Select $label' : null,
      builder: (fieldState) {
        return ValueListenableBuilder<T?>(
          valueListenable: controller,
          builder: (_, value, __) {
            return DropdownButtonFormField<T>(
              value: value,
              items: items,
              icon: Icon(Icons.arrow_drop_down, color: Colors.grey.shade700),
              decoration:
                  buildAppInputDecoration(
                    context: context,
                    hintText: hintText ?? label,
                    prefixIcon: icon,
                  ).copyWith(
                    labelText: label,
                    // ✅ Keep the same filled background
                    filled: true,
                    fillColor: Colors.grey[200],

                    // ✅ Match text + label styles
                    labelStyle: TextStyle(
                      color: fieldState.hasError
                          ? Colors.red
                          : AppColors.primaryColor.withOpacity(0.8),
                      fontWeight: FontWeight.w600,
                      fontSize: w * 0.04,
                    ),
                    floatingLabelStyle: TextStyle(
                      color: fieldState.hasError
                          ? Colors.red
                          : AppColors.primaryColor,
                      fontWeight: FontWeight.bold,
                      fontSize: w * 0.042,
                    ),

                    // ✅ Built-in error handling
                    errorText: fieldState.hasError
                        ? fieldState.errorText
                        : null,

                    // ✅ Responsive padding
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: w * 0.05,
                      vertical: h * 0.02,
                    ),
                  ),
              onChanged: (val) {
                controller.value = val;
                fieldState.didChange(val);
              },
            );
          },
        );
      },
    );
  }
}
