import 'package:flutter/material.dart';
import 'package:visamanager/core/config/app_colors.dart';
import 'package:visamanager/core/config/app_responsive.dart';
import 'package:visamanager/core/widgets/custom_textfield.dart'; // for buildAppInputDecoration()

class CustomDropdownField<T> extends StatefulWidget {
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
  State<CustomDropdownField<T>> createState() => _CustomDropdownFieldState<T>();
}

class _CustomDropdownFieldState<T> extends State<CustomDropdownField<T>>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _iconRotation;
  bool _isDropdownOpen = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );
    _iconRotation = Tween<double>(
      begin: 0,
      end: 0.5,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
  }

  void _toggleDropdown(bool open) {
    if (open) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
    setState(() => _isDropdownOpen = open);
  }

  @override
  Widget build(BuildContext context) {
    final w = Responsive.screenWidth(context);
    final h = Responsive.screenHeight(context);

    return FormField<T>(
      validator: (_) =>
          widget.controller.value == null ? 'Select ${widget.label}' : null,
      builder: (fieldState) {
        return ValueListenableBuilder<T?>(
          valueListenable: widget.controller,
          builder: (_, value, _) {
            return DropdownButtonFormField<T>(
              initialValue: value,
              items: widget.items,
              dropdownColor: Colors.white,
              borderRadius: BorderRadius.circular(w * 0.05),
              icon: RotationTransition(
                turns: _iconRotation,
                child: Icon(
                  widget.icon,
                  color: _isDropdownOpen
                      ? AppColors.primaryColor
                      : Colors.grey[600],
                  size: w * 0.06,
                ),
              ),

              // ✅ Reuse same InputDecoration as TextField
              decoration:
                  buildAppInputDecoration(
                    context: context,
                    hintText: widget.label,
                    prefixIcon: Icons.arrow_drop_down, // For visual consistency
                  ).copyWith(
                    // Override only what’s specific to dropdown
                    labelText: widget.label,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: w * 0.05,
                      vertical: h * 0.018,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(w * 0.08),
                      borderSide: BorderSide(
                        color: fieldState.hasError
                            ? Colors.red
                            : _isDropdownOpen
                            ? AppColors.primaryColor
                            : Colors.grey.shade400,
                        width: w * 0.0025,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(w * 0.08),
                      borderSide: BorderSide(
                        color: AppColors.primaryColor,
                        width: w * 0.004,
                      ),
                    ),
                    errorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(w * 0.08),
                      borderSide: BorderSide(
                        color: Colors.red,
                        width: w * 0.004,
                      ),
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(w * 0.08),
                      borderSide: BorderSide(
                        color: Colors.red,
                        width: w * 0.004,
                      ),
                    ),
                    errorText: fieldState.errorText,
                  ),

              onTap: () => _toggleDropdown(!_isDropdownOpen),
              onChanged: (val) {
                widget.controller.value = val;
                fieldState.didChange(val);
                _toggleDropdown(false);
              },
            );
          },
        );
      },
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
