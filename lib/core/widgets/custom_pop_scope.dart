import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:visamanager/core/config/app_colors.dart';
import 'package:visamanager/core/config/app_fonts.dart';
import 'package:visamanager/core/config/app_responsive.dart';
import 'package:visamanager/core/widgets/custom_button.dart';

class CustomPopScope extends StatelessWidget {
  const CustomPopScope({super.key, required this.content});
  final Widget content;

  @override
  Widget build(BuildContext context) {
    return PopScope<bool>(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          showGeneralDialog(
            context: context,
            barrierLabel: "Exit Dialog",
            barrierDismissible: true,
            barrierColor: Colors.black.withValues(alpha: 0.4),
            transitionDuration: const Duration(milliseconds: 350),
            pageBuilder: (context, anim1, anim2) => const SizedBox(),
            transitionBuilder: (context, anim, _, _) {
              final curved = CurvedAnimation(
                parent: anim,
                curve: Curves.easeOutCubic,
              );

              return FadeTransition(
                opacity: curved,
                child: ScaleTransition(
                  scale: Tween<double>(begin: 0.95, end: 1.0).animate(curved),
                  child: _ExitDialog(),
                ),
              );
            },
          );
        }
      },
      child: content,
    );
  }
}

class _ExitDialog extends StatelessWidget {
  const _ExitDialog();

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);
    final w = Responsive.screenWidth(context);
    final h = Responsive.screenHeight(context);

    return BackdropFilter(
      filter: ImageFilter.blur(
        sigmaX: 5,
        sigmaY: 5,
      ), // 🌫️ Frosted glass effect
      child: Center(
        child: Material(
          color: Colors.transparent,
          child: Container(
            margin: EdgeInsets.symmetric(
              horizontal: isMobile ? w * 0.08 : w * 0.3,
            ),
            padding: EdgeInsets.symmetric(
              horizontal: isMobile ? w * 0.06 : w * 0.05,
              vertical: isMobile ? h * 0.03 : h * 0.04,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(w * 0.05),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.15),
                  blurRadius: 25,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Theme(
              data: Theme.of(context).copyWith(
                splashColor: Colors.transparent,
                highlightColor: Colors.transparent,
                focusColor: Colors.transparent,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // 🧭 Header Icon
                  Container(
                    width: w * 0.18,
                    height: w * 0.18,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [
                          AppColors.primaryColor,
                          AppColors.navbarselectediconcolor,
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primaryColor.withValues(alpha: 0.25),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.exit_to_app_rounded,
                      color: Colors.white,
                      size: 38,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // 🩶 Title
                  Text(
                    'Exit App?',
                    style: AppFonts.titleStyle.copyWith(
                      fontSize: isMobile ? 20 : 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryColor,
                    ),
                  ),
                  const SizedBox(height: 10),

                  // 📄 Message
                  Text(
                    'Do you really want to exit the app?',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: isMobile ? 15 : 17,
                      color: Colors.grey[700],
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 28),

                  // 🎛 Buttons
                  Row(
                    children: [
                      Expanded(
                        child: CustomButton(
                          text: 'No',
                          onPressed: () => Navigator.of(context).pop(false),
                          height: h * 0.055,
                        ),
                      ),
                      SizedBox(width: w * 0.04),
                      Expanded(
                        child: CustomButton(
                          text: 'Yes',
                          onPressed: () {
                            Navigator.of(context).pop(true);
                            SystemNavigator.pop();
                          },
                          height: h * 0.055,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
