import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppFonts {
  static TextStyle textStyle = TextStyle(
    fontSize: 18,
    fontFamily: GoogleFonts.roboto().fontFamily,
  );
  static TextStyle appbartitleStyle = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.bold,
    fontFamily: GoogleFonts.roboto().fontFamily,
    color: Colors.black,
  );
  static TextStyle titleStyle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.bold,
    fontFamily: GoogleFonts.roboto().fontFamily,
  );
  static TextStyle buttonStyle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.bold,
    fontFamily: GoogleFonts.roboto().fontFamily,
    color: Colors.white,
  );

  static TextStyle subtitleStyle = TextStyle(
    fontSize: 14,
    fontFamily: GoogleFonts.roboto().fontFamily,
    color: Colors.grey[600],
  );
}
