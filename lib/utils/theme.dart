import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:myapp/utils/colors.dart';

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      primaryColor: AppColors.primary,
      scaffoldBackgroundColor: AppColors.accent,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primary,
        secondary: AppColors.secondary,
        onPrimary: AppColors.accent,
      ),
      textTheme: TextTheme(
        displayLarge:
            GoogleFonts.oswald(fontSize: 57, fontWeight: FontWeight.bold),
        titleLarge:
            GoogleFonts.roboto(fontSize: 22, fontWeight: FontWeight.w500),
        bodyMedium: GoogleFonts.openSans(fontSize: 14),
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      primaryColor: AppColors.primary,
      scaffoldBackgroundColor: AppColors.secondary,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primary,
        secondary: AppColors.accent,
        onPrimary: AppColors.secondary,
      ),
      textTheme: TextTheme(
        displayLarge: GoogleFonts.oswald(
            fontSize: 57, fontWeight: FontWeight.bold, color: AppColors.accent),
        titleLarge: GoogleFonts.roboto(
            fontSize: 22, fontWeight: FontWeight.w500, color: AppColors.accent),
        bodyMedium: GoogleFonts.openSans(fontSize: 14, color: AppColors.accent),
      ),
    );
  }
}
