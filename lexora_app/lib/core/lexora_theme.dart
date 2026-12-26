import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Refined Lexora design system inspired by clean modern bento/pill UI:
/// Airy alabaster canvas, deep obsidian navy pills, royal navy hero surfaces,
/// and warm champagne-gold accents honoring Lexora's LegalTech identity.
class LexoraColors {
  static const Color obsidian = Color(0xFF0C172B);
  static const Color navy = Color(0xFF172B4D);
  static const Color navyLight = Color(0xFF28436E);
  static const Color navyGlow = Color(0xFF335487);
  static const Color canvas = Color(0xFFF4F6FA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceWarm = Color(0xFFFAF9F5);
  static const Color border = Color(0xFFE5E9F0);
  static const Color textPrimary = Color(0xFF0F1B2D);
  static const Color textMuted = Color(0xFF5F6D82);
  static const Color gold = Color(0xFFC6A45B);
  static const Color goldBright = Color(0xFFE5CB8E);
  static const Color goldSoft = Color(0xFFF7F0DE);
  static const Color success = Color(0xFF226B4D);
  static const Color successSoft = Color(0xFFE8F4EE);
  static const Color warning = Color(0xFF8C5B12);
  static const Color warningSoft = Color(0xFFFCF3E3);
  static const Color danger = Color(0xFFB33A3A);
  static const Color dangerSoft = Color(0xFFFBEBEB);
  static const Color onNavyMuted = Color(0xFFCED8EA);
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
        onSecondary: LexoraColors.obsidian,
        surface: LexoraColors.surface,
        onSurface: LexoraColors.textPrimary,
        error: LexoraColors.danger,
        onError: Colors.white,
      ),
      textTheme: baseText.copyWith(
        displaySmall: headingFont.copyWith(
          fontSize: 32,
          fontWeight: FontWeight.w800,
          color: LexoraColors.obsidian,
          letterSpacing: -0.6,
          height: 1.15,
        ),
        headlineMedium: headingFont.copyWith(
          fontSize: 28,
          fontWeight: FontWeight.w800,
          color: LexoraColors.obsidian,
          letterSpacing: -0.5,
          height: 1.15,
        ),
        titleLarge: headingFont.copyWith(
          fontSize: 20,
          fontWeight: FontWeight.w800,
          color: LexoraColors.obsidian,
          letterSpacing: -0.3,
          height: 1.2,
        ),
        titleMedium: headingFont.copyWith(
          fontSize: 16,
          fontWeight: FontWeight.w800,
          color: LexoraColors.obsidian,
          height: 1.25,
        ),
        titleSmall: headingFont.copyWith(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: LexoraColors.obsidian,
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
        foregroundColor: LexoraColors.obsidian,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.manrope(
          fontSize: 19,
          fontWeight: FontWeight.w800,
          color: LexoraColors.obsidian,
          letterSpacing: -0.2,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: LexoraColors.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: LexoraColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: LexoraColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: LexoraColors.navy, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: LexoraColors.danger),
        ),
        hintStyle: GoogleFonts.inter(
          fontSize: 14,
          color: LexoraColors.textMuted,
        ),
        labelStyle: GoogleFonts.inter(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: LexoraColors.textPrimary,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: LexoraColors.obsidian,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 52),
          elevation: 0,
          shape: const StadiumBorder(),
          textStyle: GoogleFonts.inter(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.1,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: LexoraColors.obsidian,
          backgroundColor: LexoraColors.surface,
          minimumSize: const Size(double.infinity, 52),
          side: const BorderSide(color: LexoraColors.border, width: 1.2),
          shape: const StadiumBorder(),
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
        backgroundColor: LexoraColors.obsidian,
        contentTextStyle: GoogleFonts.inter(color: Colors.white, fontSize: 13.5),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) => Colors.white),
        trackColor: WidgetStateProperty.resolveWith((states) =>
            states.contains(WidgetState.selected)
                ? LexoraColors.navyLight
                : const Color(0xFFD5DCE6)),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
    );
  }
}
