import 'package:flutter/material.dart';
import 'package:visamanager/core/config/app_colors.dart';
import 'package:visamanager/core/config/app_responsive.dart';

/// ✅ Reusable InputDecoration builder
InputDecoration buildAppInputDecoration({
  required BuildContext context,
  required String hintText,
  required IconData prefixIcon,
  Widget? suffixIcon,
  String? prefixText,
}) {
  final w = Responsive.screenWidth(context);
  final h = Responsive.screenHeight(context);

  return InputDecoration(
    labelText: hintText, // Floating label
    alignLabelWithHint: true,

    // 🟦 Label color dynamically adapts based on focus/error
    labelStyle: TextStyle(color: Colors.grey.shade600, fontSize: w * 0.035),
    floatingLabelStyle: WidgetStateTextStyle.resolveWith((
      Set<WidgetState> states,
    ) {
      if (states.contains(WidgetState.error)) {
        return TextStyle(color: Colors.red, fontWeight: FontWeight.w600);
      }
      if (states.contains(WidgetState.focused)) {
        return TextStyle(
          color: AppColors.primaryColor,
          fontWeight: FontWeight.w600,
        );
      }
      return TextStyle(color: Colors.grey.shade600);
    }),

    prefixIcon: Padding(
      padding: EdgeInsets.only(left: w * 0.035, right: 0.0),
      child: Icon(prefixIcon, color: AppColors.primaryColor, size: w * 0.055),
    ),
    prefixIconConstraints: BoxConstraints(
      minWidth: w * 0.06,
      minHeight: w * 0.08,
    ),
    suffixIcon: suffixIcon,
    prefixText: prefixText,
    prefixStyle: TextStyle(color: Colors.black87, fontSize: w * 0.045),

    filled: true,
    fillColor: Colors.grey[200],
    contentPadding: EdgeInsets.symmetric(
      horizontal: w * 0.05,
      vertical: h * 0.018,
    ),

    // 🟩 Border states
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(w * 0.08),
      borderSide: BorderSide.none,
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(w * 0.08),
      borderSide: BorderSide(color: Colors.grey.shade400, width: w * 0.0025),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(w * 0.08),
      borderSide: BorderSide(color: AppColors.primaryColor, width: w * 0.004),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(w * 0.08),
      borderSide: BorderSide(color: Colors.red, width: w * 0.004),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(w * 0.08),
      borderSide: BorderSide(color: Colors.red, width: w * 0.004),
    ),
  );
}

/// ✅ Generic TextField (normal / password)
class CustomTextField extends StatefulWidget {
  final TextEditingController controller;
  final String hintText;
  final IconData icon;
  final String? Function(String?)? validator;
  final TextInputType keyboardType;
  final bool isPassword;
  final bool enabled;

  const CustomTextField({
    super.key,
    required this.controller,
    required this.hintText,
    required this.icon,
    this.validator,
    this.keyboardType = TextInputType.text,
    this.isPassword = false,
    this.enabled = true,
  });

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  bool _obscureText = true;

  @override
  Widget build(BuildContext context) {
    final w = Responsive.screenWidth(context);

    return TextFormField(
      controller: widget.controller,
      enabled: widget.enabled,
      keyboardType: widget.keyboardType,
      obscureText: widget.isPassword ? _obscureText : false,
      validator: widget.validator,
      decoration: buildAppInputDecoration(
        context: context,
        hintText: widget.hintText,
        prefixIcon: widget.icon,
        suffixIcon: widget.isPassword
            ? IconButton(
                icon: Icon(
                  _obscureText ? Icons.visibility_off : Icons.visibility,
                  color: Colors.grey,
                  size: w * 0.055,
                ),
                onPressed: () => setState(() => _obscureText = !_obscureText),
              )
            : null,
      ),
    );
  }
}

class PhoneTextField extends StatelessWidget {
  final TextEditingController controller;
  final String? Function(String?)? validator;
  final bool enabled;

  const PhoneTextField({
    super.key,
    required this.controller,
    this.validator,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final w = Responsive.screenWidth(context);

    return TextFormField(
      controller: controller,
      enabled: enabled,
      keyboardType: TextInputType.phone,
      maxLength: 10,
      validator: validator,
      decoration:
          buildAppInputDecoration(
            context: context,
            hintText: "Enter your phone number",
            prefixIcon: Icons.phone,
          ).copyWith(
            counterText: "",
            prefixIcon: Padding(
              padding: EdgeInsets.only(left: w * 0.035, right: w * 0.01),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.phone,
                    color: AppColors.primaryColor,
                    size: w * 0.055,
                  ),
                  SizedBox(width: w * 0.01),
                  Text(
                    "+92",
                    style: TextStyle(
                      color: Colors.black87,
                      fontSize: w * 0.04,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
    );
  }
}
