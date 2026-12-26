import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Original Lexora LegalTech Design System:
/// Warm parchment ivory canvas, deep midnight navy authority, antique bronze-gold
/// accents, architectural rounded corners, and crisp hairline dividers.
class LexoraColors {
  static const Color obsidian = Color(0xFF101C32);
  static const Color navy = Color(0xFF162846);
  static const Color navyLight = Color(0xFF2B456F);
  static const Color canvas = Color(0xFFF7F5F0);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceWarm = Color(0xFFFCFBF8);
  static const Color border = Color(0xFFE3DFD5);
  static const Color textPrimary = Color(0xFF182233);
  static const Color textMuted = Color(0xFF636E80);
  static const Color gold = Color(0xFFB38E4E);
  static const Color goldBright = Color(0xFFD8BC84);
  static const Color goldSoft = Color(0xFFF4EDE0);
  static const Color success = Color(0xFF1F6A4A);
  static const Color successSoft = Color(0xFFE7F3ED);
  static const Color warning = Color(0xFF8E5A10);
  static const Color warningSoft = Color(0xFFFBF2E1);
  static const Color danger = Color(0xFFAA3838);
  static const Color dangerSoft = Color(0xFFF9ECEC);
  static const Color onNavyMuted = Color(0xFFCFD8E8);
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
          fontSize: 30,
          fontWeight: FontWeight.w800,
          color: LexoraColors.obsidian,
          letterSpacing: -0.5,
          height: 1.18,
        ),
        headlineMedium: headingFont.copyWith(
          fontSize: 24,
          fontWeight: FontWeight.w800,
          color: LexoraColors.obsidian,
          letterSpacing: -0.4,
          height: 1.2,
        ),
        titleLarge: headingFont.copyWith(
          fontSize: 19,
          fontWeight: FontWeight.w800,
          color: LexoraColors.obsidian,
          letterSpacing: -0.2,
        ),
        titleMedium: headingFont.copyWith(
          fontSize: 16,
          fontWeight: FontWeight.w800,
          color: LexoraColors.obsidian,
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
          fontSize: 18.5,
          fontWeight: FontWeight.w800,
          color: LexoraColors.obsidian,
          letterSpacing: -0.2,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: LexoraColors.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: LexoraColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: LexoraColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: LexoraColors.navy, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: LexoraColors.danger),
        ),
        hintStyle: GoogleFonts.inter(fontSize: 14, color: LexoraColors.textMuted),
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
          minimumSize: const Size(double.infinity, 48),
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          textStyle: GoogleFonts.inter(fontSize: 14.5, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: LexoraColors.obsidian,
          backgroundColor: LexoraColors.surface,
          minimumSize: const Size(double.infinity, 48),
          side: const BorderSide(color: LexoraColors.border, width: 1.2),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          textStyle: GoogleFonts.inter(fontSize: 14.5, fontWeight: FontWeight.w600),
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.all(Colors.white),
        trackColor: WidgetStateProperty.resolveWith((states) =>
            states.contains(WidgetState.selected)
                ? LexoraColors.navy
                : const Color(0xFFD5D1C7)),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
    );
  }
}
