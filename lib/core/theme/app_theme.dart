import 'package:flutter/material.dart';

class AppTheme {
  static const Color bgDark = Color(0xFF0B0F1A);
  static const Color cardDark = Color(0xFF131B2E);
  static const Color cardElevated = Color(0xFF1A243D);
  static const Color borderDark = Color(0xFF232F4D);

  static const Color primaryPurple = Color(0xFF7C5DFA);
  static const Color accentTeal = Color(0xFF14B8A6);
  static const Color accentAmber = Color(0xFFEAB308);
  static const Color accentBlue = Color(0xFF3B82F6);
  static const Color accentRose = Color(0xFFF43F5E);
  static const Color flashcardCream = Color(0xFFF5F0E6);

  static const Color textPrimary = Color(0xFFF8FAFC);
  static const Color textSecondary = Color(0xFF94A3B8);

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: bgDark,
      colorScheme: const ColorScheme.dark(
        primary: primaryPurple,
        secondary: accentTeal,
        surface: cardDark,
      ),
      textTheme: ThemeData.dark().textTheme.apply(
            fontFamily: 'Plus Jakarta Sans',
            bodyColor: textPrimary,
            displayColor: textPrimary,
          ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: textPrimary,
          fontSize: 19,
          fontWeight: FontWeight.w700,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cardDark,
        hintStyle: const TextStyle(color: textSecondary, fontSize: 14),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: borderDark),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: borderDark),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: primaryPurple, width: 1.5),
        ),
      ),
    );
  }
}
