import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const Color primaryBlack = Color(0xFF000000);
  static const Color primaryWhite = Color(0xFFFFFFFF);
  static const Color surfaceLight = Color(0xFFF5F5F5);
  static const Color searchBarGray = Color(0xFFE8E8E8);
  static const Color cardBackground = Color(0xFFFFFFFF);
  static const Color mediumGray = Color(0xFF9E9E9E);
  static const Color textGray = Color(0xFF757575);
  static const Color textLightGray = Color(0xFFBDBDBD);
  static const Color textDark = Color(0xFF212121);
  static const Color accentGray = Color(0xFFBDBDBD);
  static const Color buttonGray = Color(0xFFE0E0E0);
  static const Color darkGray = Color(0xFF1A1A1A);
  static const Color primaryGold = Color(0xFFD4AF37);
  static const Color surfaceDark = Color(0xFF0D0D0D);
  static const Color cardDark = Color(0xFF1A1A1A);

  // Primary luxury font (default): Montserrat
  // Alternative royal serif font option: Cinzel
  static const String fontFamily = 'Montserrat';

  static const TextTheme _baseTextTheme = TextTheme(
    displayLarge: TextStyle(
      color: primaryWhite,
      fontSize: 48,
      fontWeight: FontWeight.bold,
      fontFamily: fontFamily,
    ),
    displayMedium: TextStyle(
      color: primaryWhite,
      fontSize: 40,
      fontWeight: FontWeight.bold,
      fontFamily: fontFamily,
    ),
    displaySmall: TextStyle(
      color: primaryWhite,
      fontSize: 32,
      fontWeight: FontWeight.bold,
      fontFamily: fontFamily,
    ),
    headlineLarge: TextStyle(
      color: primaryWhite,
      fontSize: 28,
      fontWeight: FontWeight.bold,
      fontFamily: fontFamily,
    ),
    headlineMedium: TextStyle(
      color: primaryWhite,
      fontSize: 24,
      fontWeight: FontWeight.bold,
      fontFamily: fontFamily,
    ),
    headlineSmall: TextStyle(
      color: primaryWhite,
      fontSize: 20,
      fontWeight: FontWeight.w600,
      fontFamily: fontFamily,
    ),
    titleLarge: TextStyle(
      color: primaryWhite,
      fontSize: 18,
      fontWeight: FontWeight.w600,
      fontFamily: fontFamily,
    ),
    titleMedium: TextStyle(
      color: primaryWhite,
      fontSize: 16,
      fontWeight: FontWeight.w600,
      fontFamily: fontFamily,
    ),
    titleSmall: TextStyle(
      color: primaryWhite,
      fontSize: 14,
      fontWeight: FontWeight.w600,
      fontFamily: fontFamily,
    ),
    bodyLarge: TextStyle(
      color: primaryWhite,
      fontSize: 16,
      fontWeight: FontWeight.normal,
      fontFamily: fontFamily,
    ),
    bodyMedium: TextStyle(
      color: textLightGray,
      fontSize: 14,
      fontWeight: FontWeight.normal,
      fontFamily: fontFamily,
    ),
    bodySmall: TextStyle(
      color: textLightGray,
      fontSize: 12,
      fontWeight: FontWeight.normal,
      fontFamily: fontFamily,
    ),
    labelLarge: TextStyle(
      color: primaryWhite,
      fontSize: 14,
      fontWeight: FontWeight.w600,
      fontFamily: fontFamily,
    ),
    labelMedium: TextStyle(
      color: primaryWhite,
      fontSize: 12,
      fontWeight: FontWeight.w500,
      fontFamily: fontFamily,
    ),
    labelSmall: TextStyle(
      color: textLightGray,
      fontSize: 11,
      fontWeight: FontWeight.normal,
      fontFamily: fontFamily,
    ),
  );

  static const TextStyle brandNameStyle = TextStyle(
    color: primaryGold,
    fontSize: 22,
    fontWeight: FontWeight.bold,
    fontFamily: fontFamily,
    letterSpacing: 2.0,
  );

  static TextStyle brandNameStyleWithSize(double fontSize) => TextStyle(
        color: primaryGold,
        fontSize: fontSize,
        fontWeight: FontWeight.bold,
        fontFamily: fontFamily,
        letterSpacing: 2.0,
      );

  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: const ColorScheme.dark(
        primary: primaryGold,
        secondary: primaryGold,
        surface: surfaceDark,
        error: Colors.red,
        onPrimary: primaryBlack,
        onSecondary: primaryBlack,
        onSurface: primaryWhite,
        onError: primaryWhite,
        brightness: Brightness.dark,
      ),
      scaffoldBackgroundColor: primaryBlack,
      appBarTheme: const AppBarTheme(
        backgroundColor: primaryBlack,
        elevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: primaryGold),
        titleTextStyle: TextStyle(
          color: primaryGold,
          fontSize: 24,
          fontWeight: FontWeight.bold,
          fontFamily: fontFamily,
          letterSpacing: 2.0,
        ),
      ),
      cardTheme: CardTheme(
        color: cardDark,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryGold,
          foregroundColor: primaryBlack,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 18),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            fontFamily: fontFamily,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primaryGold,
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontFamily: fontFamily,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cardDark,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: primaryGold, width: 1),
        ),
        labelStyle: const TextStyle(
          color: textLightGray,
          fontFamily: fontFamily,
        ),
        hintStyle: const TextStyle(
          color: textLightGray,
          fontFamily: fontFamily,
        ),
      ),
      // Apply Montserrat globally over the base luxury text theme
      textTheme: GoogleFonts.montserratTextTheme(_baseTextTheme),
    );
  }
}
