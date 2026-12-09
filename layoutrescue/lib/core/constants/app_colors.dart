import 'package:flutter/material.dart';

/// App color palette harmonized with the Layout Rescue royal-purple & gold mascot.
class AppColors {
  AppColors._();

  // Background Colors (Soft pearl-lavender + warm pastel butter-gold matching mascot)
  static const Color backgroundCream = Color(0xFFF9F7FF);
  static const Color backgroundWarm = Color(0xFFFFF0BF);
  static const Color backgroundLightYellow = Color(0xFFFFF7DC);

  // Primary Text & Main Brand (Mascot deep plum-indigo ink outline)
  static const Color primaryNavy = Color(0xFF21153B);
  static const Color darkIndigo = Color(0xFF1A1030);
  static const Color textMuted = Color(0xFF6B6580);
  static const Color textBody = Color(0xFF3A3252);

  // Card Containers & Accents (Periwinkle & soft lavender matching mascot screen)
  static const Color cardWhite = Color(0xFFFFFFFF);
  static const Color cardLavender = Color(0xFFEEEBFA);
  static const Color cardLightBlue = Color(0xFFDFE6FF);
  static const Color cardBorder = Color(0xFFD4CEF0);

  // Accent Colors: Mascot Spark Gold / Amber
  static const Color primaryGold = Color(0xFFFFC226);
  static const Color accentOrange = Color(0xFFF59E0B);
  static const Color goldLight = Color(0xFFFFEAAB);
  static const Color goldBorder = Color(0xFFE5A412);

  // Accent Colors: Mascot Royal Purple & Periwinkle
  static const Color softPurple = Color(0xFF6C47B5);
  static const Color deepPurple = Color(0xFF56349A);
  static const Color lightPurple = Color(0xFFECE6FF);
  static const Color purpleShape = Color(0xFFB5A6EB);
  static const Color purpleLightShape = Color(0xFFC7D2FE);

  // Exit & Alert Red
  static const Color exitRed = Color(0xFF9F1D2C);
  static const Color dangerRed = Color(0xFFDC2626);
  static const Color lightRed = Color(0xFFFEE2E2);

  // Success Green
  static const Color successGreen = Color(0xFF10B981);
  static const Color lightGreen = Color(0xFFD1FAE5);

  // Shadows
  static const List<BoxShadow> softCardShadow = [
    BoxShadow(
      color: Color(0x1221153B), // soft plum-tinted shadow
      blurRadius: 16,
      offset: Offset(0, 6),
    ),
  ];

  static const List<BoxShadow> buttonShadow = [
    BoxShadow(
      color: Color(0x2021153B),
      blurRadius: 8,
      offset: Offset(0, 4),
    ),
  ];

  static const List<BoxShadow> glowGold = [
    BoxShadow(
      color: Color(0x45FFC226),
      blurRadius: 16,
      spreadRadius: 2,
      offset: Offset(0, 4),
    ),
  ];
}
