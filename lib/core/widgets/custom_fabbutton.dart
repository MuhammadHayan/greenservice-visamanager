import 'package:flutter/material.dart';
import 'package:visamanager/core/config/app_colors.dart';

class ModernFAB extends StatefulWidget {
  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final bool isExtended; // optional: icon only or extended
  final EdgeInsets? margin;

  const ModernFAB({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.isExtended = true,
    this.margin,
  });

  @override
  State<ModernFAB> createState() => _ModernFABState();
}

class _ModernFABState extends State<ModernFAB> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final gradientColors = [
      AppColors.primaryColor.withValues(alpha: 0.95),
      AppColors.navbarselectediconcolor.withValues(alpha: 0.85),
    ];

    return Padding(
      padding: widget.margin ?? const EdgeInsets.only(bottom: 0, right: 4),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapUp: (_) => setState(() => _isPressed = false),
        onTapCancel: () => setState(() => _isPressed = false),
        child: AnimatedScale(
          duration: const Duration(milliseconds: 120),
          scale: _isPressed ? 0.96 : 1.0,
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: gradientColors,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryColor.withValues(alpha: 0.35),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: FloatingActionButton.extended(
              backgroundColor: Colors.transparent,
              elevation: 0,
              highlightElevation: 0,
              icon: Icon(widget.icon, color: Colors.white, size: 24),
              label: widget.isExtended
                  ? Text(
                      widget.label,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.5,
                      ),
                    )
                  : const SizedBox.shrink(),
              onPressed: widget.onPressed,
            ),
          ),
        ),
      ),
    );
  }
}
