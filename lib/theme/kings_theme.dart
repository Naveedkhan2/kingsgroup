import 'package:flutter/material.dart';

class KingsTheme {
  // Brand Color Tokens
  static const Color primaryRed = Color(0xFFC62828);       // King's Crimson Red
  static const Color darkRed = Color(0xFF8E0000);          // Deep Velvet Red
  static const Color accentGold = Color(0xFFD4AF37);       // Metallic Gold Accent
  static const Color lightGold = Color(0xFFF4E07B);        // Light Gold Highlight
  static const Color bgWhite = Color(0xFFFAFAFC);          // Pure Silk Canvas
  static const Color cardWhite = Color(0xFFFFFFFF);        // Clean Card Surface
  static const Color textDark = Color(0xFF1E1E24);         // Charcoal Typography
  static const Color textMuted = Color(0xFF6C757D);        // Subtitle Muted Gray
  static const Color borderGray = Color(0xFFE9ECEF);       // Subtle Input Border

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      primaryColor: primaryRed,
      scaffoldBackgroundColor: bgWhite,
      fontFamily: 'Roboto',
      colorScheme: const ColorScheme.light(
        primary: primaryRed,
        secondary: accentGold,
        surface: cardWhite,
        onPrimary: Colors.white,
        onSecondary: textDark,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: textDark),
        titleTextStyle: TextStyle(
          color: textDark,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryRed,
          foregroundColor: Colors.white,
          elevation: 4,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: borderGray, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: borderGray, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: primaryRed, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
        ),
        hintStyle: const TextStyle(color: textMuted, fontSize: 15),
      ),
    );
  }
}
