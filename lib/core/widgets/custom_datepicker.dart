import 'package:flutter/material.dart';
import 'package:visamanager/core/config/app_colors.dart';
import 'package:visamanager/core/config/app_responsive.dart';
import 'package:visamanager/core/widgets/custom_textfield.dart';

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
    final initialDate = controller.value ?? now;

    final isMobile = Responsive.isMobile(context);
    final modalHeight = isMobile ? 0.55 : 0.45; // responsive modal height
    final modalPadding = isMobile ? 16.0 : 24.0;

    await showGeneralDialog(
      context: context,
      barrierLabel: "Date Picker",
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      transitionDuration: const Duration(milliseconds: 400),
      pageBuilder: (context, anim1, anim2) {
        return Align(
          alignment: Alignment.bottomCenter,
          child: FractionallySizedBox(
            heightFactor: modalHeight,
            widthFactor: isMobile ? 1.0 : 0.6,
            child: Material(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(20),
              ),
              color: Colors.white,
              child: Padding(
                padding: EdgeInsets.all(modalPadding),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // 🔹 Handle bar
                    Container(
                      width: 50,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: Colors.grey[400],
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),

                    Text(
                      "Select $label",
                      style: TextStyle(
                        fontSize: isMobile ? 18 : 20,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryColor,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // 🗓 Calendar picker with theme
                    Expanded(
                      child: Theme(
                        data: Theme.of(context).copyWith(
                          colorScheme: ColorScheme.light(
                            primary:
                                AppColors.primaryColor, // selected date color
                            onPrimary: Colors.white, // text on selected date
                            onSurface: Colors.black87, // default text color
                          ),
                          textButtonTheme: TextButtonThemeData(
                            style: TextButton.styleFrom(
                              foregroundColor:
                                  AppColors.primaryColor, // OK/Cancel buttons
                            ),
                          ),
                        ),
                        child: CalendarDatePicker(
                          initialDate: initialDate,
                          firstDate: DateTime(1900),
                          lastDate: DateTime(2100),
                          onDateChanged: (picked) {
                            controller.value = picked;
                          },
                        ),
                      ),
                    ),

                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text(
                            "CANCEL",
                            style: TextStyle(
                              color: AppColors.primaryColor,
                              fontSize: isMobile ? 14 : 16,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            padding: EdgeInsets.symmetric(
                              horizontal: isMobile ? 18 : 24,
                              vertical: isMobile ? 10 : 12,
                            ),
                          ),
                          onPressed: () => Navigator.pop(context),
                          child: Text(
                            "OK",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: isMobile ? 14 : 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },

      // 🎞️ Smooth fade + slide transition
      transitionBuilder: (context, anim, _, child) {
        final curved = CurvedAnimation(
          parent: anim,
          curve: Curves.easeInOutCubic,
        );
        final offsetAnim = Tween<Offset>(
          begin: const Offset(0, 1),
          end: Offset.zero,
        ).animate(curved);

        return SlideTransition(
          position: offsetAnim,
          child: FadeTransition(opacity: curved, child: child),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final w = Responsive.screenWidth(context);
    final h = Responsive.screenHeight(context);
    final isMobile = Responsive.isMobile(context);

    return ValueListenableBuilder<DateTime?>(
      valueListenable: controller,
      builder: (context, selectedDate, _) {
        final dateText = selectedDate == null
            ? ''
            : "${selectedDate.day.toString().padLeft(2, '0')}-"
                  "${selectedDate.month.toString().padLeft(2, '0')}-"
                  "${selectedDate.year}";

        return GestureDetector(
          onTap: () => _pickDate(context),
          child: AbsorbPointer(
            absorbing: true,
            child: TextFormField(
              readOnly: true,
              controller: TextEditingController(text: dateText),
              validator: (_) =>
                  controller.value == null ? 'Please select $label' : null,
              style: TextStyle(
                fontSize: isMobile ? w * 0.04 : w * 0.025,
                color: Colors.black87,
              ),
              decoration:
                  buildAppInputDecoration(
                    context: context,
                    hintText: label,
                    prefixIcon: icon,
                  ).copyWith(
                    hintStyle: TextStyle(
                      fontSize: isMobile ? w * 0.035 : w * 0.022,
                      color: Colors.grey[600],
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: isMobile ? w * 0.045 : w * 0.03,
                      vertical: isMobile ? h * 0.018 : h * 0.015,
                    ),
                  ),
            ),
          ),
        );
      },
    );
  }
}
