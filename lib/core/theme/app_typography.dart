import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTypography {
  // Jost по умолчанию
  static TextTheme textTheme = GoogleFonts.jostTextTheme().copyWith(
    // Heading / h2 : size 20.74, regular, цвет 134D60
    titleLarge: GoogleFonts.jost(
      fontSize: 20.74,
      fontWeight: FontWeight.w400,
      color: AppColors.textPrimary,
      height: 1.2,
      letterSpacing: 0,
    ),
    // Heading / Large : 18.22, regular
    titleMedium: GoogleFonts.jost(
      fontSize: 18.22,
      fontWeight: FontWeight.w400,
      color: AppColors.textPrimary,
      height: 1.25,
    ),
    // Button / Regular : 17.07, regular
    labelLarge: GoogleFonts.jost(
      fontSize: 17.07,
      fontWeight: FontWeight.w400,
      color: AppColors.surface,
      height: 1.25,
    ),
    // Подзаголовок/описание: 17.07, weight 500 (medium), цвет 568196
    bodyMedium: GoogleFonts.jost(
      fontSize: 17.07,
      fontWeight: FontWeight.w500,
      color: AppColors.textSecondary,
      height: 1.35,
    ),
  );
}