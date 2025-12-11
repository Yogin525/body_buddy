import 'package:body_buddy/app/utils/const_colors.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class CustomTextstyle {
  TextStyle bold24() {
    return GoogleFonts.poppins(
      fontSize: 24,
      fontWeight: FontWeight.w700,
      color: ConstColors.black,
    );
  }
  TextStyle bold18() {
    return GoogleFonts.poppins(
      fontSize: 18,
      fontWeight: FontWeight.w500,
      color: ConstColors.black,
    );
  }
  TextStyle buttonText() {
    return GoogleFonts.poppins(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      color: ConstColors.black,
    );
  }
}
