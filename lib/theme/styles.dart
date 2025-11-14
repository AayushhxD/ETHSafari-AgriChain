import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'colors.dart';

final ThemeData appThemeData = ThemeData(
  useMaterial3: true,
  fontFamily: GoogleFonts.poppins().fontFamily,
  colorScheme: ColorScheme.fromSeed(
    seedColor: AppColors.primaryGreen,
    primary: AppColors.primaryGreen,
    secondary: AppColors.secondaryGreen,
    background: AppColors.backgroundLight,
    brightness: Brightness.light,
  ),
  scaffoldBackgroundColor: AppColors.scaffoldBackground,
  cardTheme: CardTheme(
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    elevation: 4,
    shadowColor: AppColors.cardShadow,
  ),
  textTheme: GoogleFonts.poppinsTextTheme(),
);
