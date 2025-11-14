import 'package:flutter/material.dart';

class AppColors {
  // Primary Colors (Green Palette)
  static const Color primaryGreen = Color(
    0xFF388E3C,
  ); // A strong, vibrant green
  static const Color secondaryGreen = Color(
    0xFF66BB6A,
  ); // A slightly lighter green
  static const Color lightGreen = Color(0xFF81C784); // A soft, light green
  static const Color accentGreen = Color(
    0xFFB2FF59,
  ); // A bright, energetic green for accents
  static const Color darkGreen = Color(0xFF2E7D32); // A deep, dark green

  // Neutral Colors (Complementary to Green)
  static const Color backgroundLight = Color(
    0xFFF0F4F0,
  ); // Very light green-ish background
  static const Color backgroundMedium = Color(
    0xFFE8F5E9,
  ); // Slightly darker light green
  static const Color surfaceColor =
      Colors.white; // White for cards and surfaces
  static const Color borderColor = Color(0xFFDCDCDC); // Light grey for borders

  // Text Colors
  static const Color darkText = Color(0xFF263238); // Dark grey for primary text
  static const Color lightText = Color(
    0xFF757575,
  ); // Medium grey for secondary text
  static const Color whiteText =
      Colors.white; // White text for contrast on dark backgrounds

  // Accent Colors (Subtle and Complementary)
  static const Color accentBlue = Color(
    0xFF42A5F5,
  ); // A soft blue for informational accents
  static const Color accentYellow = Color(
    0xFFFFCA28,
  ); // A muted yellow for warnings or highlights
  static const Color beige = Color(
    0xFFF5F5DC,
  ); // Beige color for neutral backgrounds

  // Status Colors
  static const Color success = Color(0xFF4CAF50); // Standard green for success
  static const Color error = Color(0xFFEF5350); // Standard red for errors
  static const Color warning = Color(
    0xFFFFB300,
  ); // Standard orange for warnings
  static const Color info = Color(0xFF2196F3); // Standard blue for info

  // Background Colors
  static const Color cardBackground = surfaceColor;
  static const Color scaffoldBackground = backgroundLight;

  // Shadow Colors
  static const Color cardShadow = Color(0x1A000000); // Subtle shadow
  static Color shadowLight = Colors.grey.shade200;
  static Color shadowMedium = Colors.grey.shade300;
  static Color shadowDark = primaryGreen.withOpacity(0.3);

  // Opacity Colors
  static Color primaryGreenLight = primaryGreen.withOpacity(0.1);
  static Color primaryGreenMedium = primaryGreen.withOpacity(0.5);

  // Gradients
  static const LinearGradient greenGradient = LinearGradient(
    colors: [primaryGreen, secondaryGreen],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient lightGreenGradient = LinearGradient(
    colors: [secondaryGreen, lightGreen],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Helper Method for gradients with custom colors
  static LinearGradient customGradient(List<Color> colors) {
    return LinearGradient(
      colors: colors,
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );
  }

  // Shimmer Colors for loading states
  static const Color shimmerBase = Color(0xFFE0E0E0);
  static const Color shimmerHighlight = Color(0xFFF5F5F5);
}
