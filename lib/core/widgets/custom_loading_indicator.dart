import 'package:flutter/material.dart';
import 'package:visamanager/core/config/app_colors.dart';

class LoadingUtils {
  /// Show a responsive loading dialog with only a CircularProgressIndicator
  static void showLoading(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isMobile = size.width < 600;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => PopScope(
        canPop: false, // disables back button / swipe
        child: Center(
          child: SizedBox(
            width: isMobile
                ? 40
                : 60, // smaller on mobile, bigger on desktop/tablet
            height: isMobile ? 40 : 60,
            child: CircularProgressIndicator(
              strokeWidth: isMobile ? 3 : 5, // thickness adjusts with screen
              color: AppColors.primaryColor,
            ),
          ),
        ),
      ),
    );
  }

  /// Hide the loading dialog if it's visible
  static void hideLoading(BuildContext context) {
    if (Navigator.canPop(context)) {
      Navigator.of(context).pop();
    }
  }
}
