import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Exact design tokens extracted from `Lexora mobile app design.html`.
class LexoraColors {
  static const Color navy = Color(0xFF172B4D);
  static const Color navyLight = Color(0xFF263E60);
  static const Color canvas = Color(0xFFF7F6F2);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceWarm = Color(0xFFFAF9F5);
  static const Color border = Color(0xFFE4E1D9);
  static const Color textPrimary = Color(0xFF202B3C);
  static const Color textMuted = Color(0xFF5F6A7D);
  static const Color gold = Color(0xFFB89A63);
  static const Color goldSoft = Color(0xFFF5EFE3);
  static const Color success = Color(0xFF2F6A50);
  static const Color successSoft = Color(0xFFEBF3EF);
  static const Color warning = Color(0xFF8A5A17);
  static const Color warningSoft = Color(0xFFFAF2E4);
  static const Color danger = Color(0xFFA53C3C);
  static const Color dangerSoft = Color(0xFFF9ECEC);
  static const Color onNavyMuted = Color(0xFFD5DBE6);
}

class LexoraTheme {
  static ThemeData light() {
    final baseText = GoogleFonts.interTextTheme();
    final headingFont = GoogleFonts.manrope();

    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: LexoraColors.canvas,
      colorScheme: const ColorScheme.light(
        primary: LexoraColors.navy,
        onPrimary: Colors.white,
        secondary: LexoraColors.gold,
        onSecondary: LexoraColors.textPrimary,
        surface: LexoraColors.surface,
        onSurface: LexoraColors.textPrimary,
        error: LexoraColors.danger,
        onError: Colors.white,
      ),
      textTheme: baseText.copyWith(
        displaySmall: headingFont.copyWith(
          fontSize: 32,
          fontWeight: FontWeight.w800,
          color: LexoraColors.navy,
          height: 1.2,
        ),
        headlineMedium: headingFont.copyWith(
          fontSize: 24,
          fontWeight: FontWeight.w800,
          color: LexoraColors.navy,
          height: 1.25,
        ),
        titleLarge: headingFont.copyWith(
          fontSize: 20,
          fontWeight: FontWeight.w800,
          color: LexoraColors.navy,
          height: 1.25,
        ),
        titleMedium: headingFont.copyWith(
          fontSize: 16,
          fontWeight: FontWeight.w800,
          color: LexoraColors.navy,
          height: 1.25,
        ),
        titleSmall: headingFont.copyWith(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: LexoraColors.navy,
        ),
        bodyMedium: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: LexoraColors.textPrimary,
          height: 1.45,
        ),
        bodySmall: GoogleFonts.inter(
          fontSize: 12.5,
          fontWeight: FontWeight.w400,
          color: LexoraColors.textMuted,
          height: 1.4,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: LexoraColors.canvas,
        foregroundColor: LexoraColors.navy,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.manrope(
          fontSize: 18,
          fontWeight: FontWeight.w800,
          color: LexoraColors.navy,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: LexoraColors.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: LexoraColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: LexoraColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: LexoraColors.navy, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: LexoraColors.danger),
        ),
        hintStyle: GoogleFonts.inter(
          fontSize: 14,
          color: LexoraColors.textMuted,
        ),
        labelStyle: GoogleFonts.inter(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: LexoraColors.textPrimary,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: LexoraColors.navy,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 48),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          textStyle: GoogleFonts.inter(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: LexoraColors.navy,
          backgroundColor: LexoraColors.surface,
          minimumSize: const Size(double.infinity, 48),
          side: const BorderSide(color: LexoraColors.border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          textStyle: GoogleFonts.inter(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: LexoraColors.border,
        thickness: 1,
        space: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: LexoraColors.navy,
        contentTextStyle: GoogleFonts.inter(color: Colors.white, fontSize: 13.5),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: LexoraColors.surface,
        selectedItemColor: LexoraColors.navy,
        unselectedItemColor: LexoraColors.textMuted,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
    );
  }
}
