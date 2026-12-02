import'package:flutter/material.dart';
import'package:google_fonts/google_fonts.dart';
import'app_colors.dart';

class AppTextStyle {
  AppTextStyle._();

  static TextStyle get brandTitle => GoogleFonts.plusJakartaSans(
        fontSize: 30,
        fontWeight: FontWeight.w900,
        color: AppColors.textPrimaryColor,
        letterSpacing: -0.5,
      );

  static TextStyle get pageTitle => GoogleFonts.plusJakartaSans(
        fontSize: 30,
        fontWeight: FontWeight.w800,
        color: AppColors.textPrimaryColor,
        letterSpacing: -0.5,
      );

  static TextStyle get sectionTitle => GoogleFonts.plusJakartaSans(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: const Color.fromARGB(255, 35, 49, 71),
      );

  static TextStyle get body => GoogleFonts.plusJakartaSans(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: AppColors.textPrimaryColor,
      );

  static TextStyle get subtitle => GoogleFonts.plusJakartaSans(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: const Color.fromARGB(255, 25, 35, 48),
      );

  static TextStyle get button => GoogleFonts.plusJakartaSans(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimaryColor,
      );

  
  static TextStyle get qrbutton => GoogleFonts.plusJakartaSans(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: AppColors.primaryColor,
      );    
}