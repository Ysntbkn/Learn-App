import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mini_kasif/core/constants/app_colors.dart';

class AppTextStyles {
  static TextStyle get heroTitle => GoogleFonts.baloo2(
    fontSize: 44,
    fontWeight: FontWeight.w800,
    color: AppColors.ink,
    height: 1.02,
  );

  static TextStyle get pageTitle => GoogleFonts.baloo2(
    fontSize: 30,
    fontWeight: FontWeight.w800,
    color: AppColors.ink,
    height: 1.04,
  );

  static TextStyle get sectionTitle => GoogleFonts.baloo2(
    fontSize: 22,
    fontWeight: FontWeight.w800,
    color: AppColors.ink,
    height: 1.05,
  );

  static TextStyle get cardTitle => GoogleFonts.baloo2(
    fontSize: 20,
    fontWeight: FontWeight.w700,
    color: AppColors.ink,
    height: 1.08,
  );

  static TextStyle get cardSubtitle => GoogleFonts.fredoka(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.softInk,
    height: 1.3,
  );

  static TextStyle get screenSubtitle => GoogleFonts.fredoka(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    color: AppColors.softInk,
    height: 1.3,
  );

  static TextStyle get badge => GoogleFonts.fredoka(
    fontSize: 13,
    fontWeight: FontWeight.w700,
    color: AppColors.ink,
  );

  static TextStyle body({
    double size = 16,
    FontWeight weight = FontWeight.w500,
    Color color = AppColors.ink,
  }) {
    return GoogleFonts.fredoka(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: 1.28,
    );
  }
}
