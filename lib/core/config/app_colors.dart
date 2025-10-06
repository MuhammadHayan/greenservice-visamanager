import 'package:flutter/material.dart';

class AppColors {
  static Color primaryColor = Colors.teal.shade900;
  static Color navbarselectediconcolor = Colors.teal.shade400;
  static Color secondaryColor = Colors.teal.shade100;
  static const Color textColor = Colors.black;
  static Color scaffoldcolor = Colors.grey.shade200;

  // Define a MaterialColor using primaryColor (teal.shade900)
  static MaterialColor primarySwatch = MaterialColor(
    0xFF00796B, // Teal.shade900 color in hexadecimal
    <int, Color>{
      50: Color(0xFFE0F2F1), // Light shade
      100: Color(0xFFB2DFDB),
      200: Color(0xFF80CBC4),
      300: Color(0xFF4DB6AC),
      400: Color(0xFF26A69A),
      500: primaryColor, // The default primary color
      600: Color(0xFF00695C),
      700: Color(0xFF004D40),
      800: Color(0xFF00332C),
      900: Color(0xFF00251A), // Dark shade
    },
  );
}
