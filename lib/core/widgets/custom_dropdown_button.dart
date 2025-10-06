import 'package:flutter/material.dart';
import 'package:visamanager/core/config/app_colors.dart';
import 'package:visamanager/core/config/app_fonts.dart';

class CustomDropdownField extends StatelessWidget {
  final String label;
  final String? initialValue;
  final List<String> items;
  final void Function(String?) onChanged;
  final String? Function(String?)? validator;
  final double? labelFontSize;
  final bool showCurrencyPrefix; // ✅ new flag

  const CustomDropdownField({
    super.key,
    required this.label,
    required this.initialValue,
    required this.items,
    required this.onChanged,
    this.validator,
    this.labelFontSize,
    this.showCurrencyPrefix = false, // ✅ default false
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      initialValue: initialValue,
      decoration: InputDecoration(
        labelText: label,
        floatingLabelStyle: TextStyle(
          color: AppColors.primaryColor,
          fontWeight: FontWeight.w600,
        ),
        labelStyle: TextStyle(
          color: Colors.grey[700],
          fontWeight: FontWeight.w600,
          fontSize: labelFontSize ?? 12,
        ),
        filled: true,
        fillColor: AppColors.secondaryColor,
        border: OutlineInputBorder(
          borderSide: BorderSide(
            color: AppColors.primaryColor.withValues(alpha: 0.3),
          ),
          borderRadius: BorderRadius.circular(10),
        ),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(
            color: AppColors.primaryColor.withValues(alpha: 0.5),
          ),
          borderRadius: BorderRadius.circular(10),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: AppColors.primaryColor, width: 2),
          borderRadius: BorderRadius.circular(10),
        ),
        errorBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Colors.red, width: 1.5),
          borderRadius: BorderRadius.circular(10),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Colors.red, width: 2),
          borderRadius: BorderRadius.circular(10),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 10,
        ),
      ),
      dropdownColor: AppColors.secondaryColor,
      iconEnabledColor: AppFonts.subtitleStyle.color,
      items: items
          .map(
            (item) => DropdownMenuItem(
              value: item,
              child: Text(
                showCurrencyPrefix ? "Rs $item" : item, // ✅ flexible
                style: AppFonts.subtitleStyle,
              ),
            ),
          )
          .toList(),
      onChanged: onChanged,
      validator:
          validator ?? (val) => val == null ? "$label is required" : null,
    );
  }
}
