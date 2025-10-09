import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:visamanager/core/config/app_colors.dart';
import 'package:visamanager/core/config/app_fonts.dart';
import 'package:visamanager/core/config/app_responsive.dart';

class CustomPopScope extends StatelessWidget {
  const CustomPopScope({super.key, required this.content});
  final Widget content;

  @override
  Widget build(BuildContext context) {
    return PopScope<bool>(
      canPop: false, // Allow pop gestures
      onPopInvokedWithResult: (didPop, result) {
        // Handle the result when pop is invoked
        if (!didPop) {
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              backgroundColor: Colors.white,
              title: Text(
                'Exit App',
                style: AppFonts.titleStyle.copyWith(
                  fontSize: Responsive.screenWidth(context) < 600 ? 18 : 22,
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Do you really want to exit the',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: Responsive.screenWidth(context) < 600
                          ? 16
                          : 18, // Adjust font size
                      color: Colors.grey,
                    ),
                  ),
                  Text(
                    'app?',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: Responsive.screenWidth(context) < 600
                          ? 16
                          : 18, // Adjust font size
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
              actions: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    CustomButtons(
                      text: 'No',
                      onPress: () {
                        Navigator.of(context).pop(false);
                      },
                    ),
                    CustomButtons(
                      text: 'Yes',
                      onPress: () {
                        Navigator.of(context).pop(true);
                        SystemNavigator.pop();
                      },
                    ),
                  ],
                ),
              ],
            ),
          );
        }
      },
      child: content,
    );
  }
}

class CustomButtons extends StatelessWidget {
  const CustomButtons({super.key, required this.text, required this.onPress});
  final String text;
  final VoidCallback onPress;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPress,
      child: Container(
        height:
            Responsive.screenHeight(context) *
            0.06, // Adjust button height dynamically
        width:
            Responsive.screenWidth(context) *
            0.3, // Adjust button width dynamically
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          gradient: LinearGradient(
            colors: [AppColors.primaryColor, AppColors.secondaryColor],
          ),
        ),
        child: Center(
          child: Text(
            text,
            style: AppFonts.buttonStyle.copyWith(
              fontSize: Responsive.screenWidth(context) < 600 ? 14 : 16,
            ),
          ),
        ),
      ),
    );
  }
}
