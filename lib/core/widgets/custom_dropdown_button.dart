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
            return AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOut,
              decoration: BoxDecoration(
                color: _isDropdownOpen
                    ? AppColors.primaryColor.withValues(alpha: 0.08)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: DropdownButtonFormField<T>(
                initialValue: value,
                items: widget.items,
                icon: RotationTransition(
                  turns: _iconRotation,
                  child: Icon(
                    widget.icon,
                    color: _isDropdownOpen
                        ? AppColors.primaryColor
                        : Colors.grey[600],
                  ),
                ),
                decoration:
                    buildAppInputDecoration(
                      context: context,
                      hintText: widget.hintText ?? widget.label,
                      prefixIcon: Icons.arrow_drop_down,
                    ).copyWith(
                      labelText: widget.label,
                      filled: true,
                      fillColor: Colors.grey[200],
                      labelStyle: TextStyle(
                        color: fieldState.hasError
                            ? Colors.red
                            : AppColors.primaryColor.withValues(alpha: 0.8),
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
                      errorText: fieldState.hasError
                          ? fieldState.errorText
                          : null,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: w * 0.05,
                        vertical: h * 0.02,
                      ),
                    ),
                onTap: () {
                  _toggleDropdown(!_isDropdownOpen);
                },
                onChanged: (val) {
                  widget.controller.value = val;
                  fieldState.didChange(val);
                  _toggleDropdown(false);
                },
                dropdownColor: Colors.white,
                borderRadius: BorderRadius.circular(14),
              ),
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
