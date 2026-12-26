import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Lexora Sovereign Black & Gold LegalTech Design System:
/// Crafted around deep obsidian-black surfaces (#0A0E14) paired with burnished
/// courthouse gold (#C8A252 / #E4C580), warm champagne-ivory typography (#F4EFE6),
/// and editorial serif display headings (Playfair Display + Inter).
class LexoraColors {
  // Core dark surfaces
  static const Color deepBlack = Color(0xFF070A0F);
  static const Color canvas = Color(0xFF0A0E14);
  static const Color surface = Color(0xFF131922);
  static const Color surfaceWarm = Color(0xFF1A2230);
  static const Color cardDark = Color(0xFF161E2B);
  static const Color border = Color(0xFF283244);

  // Foreground / typography tokens (high contrast on obsidian black)
  static const Color obsidian = Color(0xFFF4EFE6); // Primary display/title ink
  static const Color textPrimary = Color(0xFFECE6DA); // Body ink
  static const Color textMuted = Color(0xFF98A3B3); // Secondary muted ink
  static const Color onNavyMuted = Color(0xFFA7B1C2);
  static const Color onGold = Color(0xFF0A0E14); // Crisp dark ink on gold CTAs

  // Sovereign Gold accent tokens (mapped to navy aliases so every screen stays cohesive)
  static const Color navy = Color(0xFFC8A252);
  static const Color navyLight = Color(0xFFE4C580);
  static const Color gold = Color(0xFFC8A252);
  static const Color goldBright = Color(0xFFE4C580);
  static const Color goldSoft = Color(0xFF231D12);

  // Semantic dark-tuned status colors
  static const Color success = Color(0xFF4CC38A);
  static const Color successSoft = Color(0xFF10281F);
  static const Color warning = Color(0xFFE9AE4E);
  static const Color warningSoft = Color(0xFF2A2010);
  static const Color danger = Color(0xFFE26C6C);
  static const Color dangerSoft = Color(0xFF2C1518);
}

class LexoraTheme {
  static ThemeData light() => dark();

  static ThemeData dark() {
    final baseText = GoogleFonts.interTextTheme(ThemeData.dark().textTheme);
    final serifFont = GoogleFonts.plusJakartaSans();

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: LexoraColors.canvas,
      canvasColor: LexoraColors.canvas,
      colorScheme: const ColorScheme.dark(
        primary: LexoraColors.gold,
        onPrimary: LexoraColors.onGold,
        secondary: LexoraColors.goldBright,
        onSecondary: LexoraColors.onGold,
        surface: LexoraColors.surface,
        onSurface: LexoraColors.textPrimary,
        error: LexoraColors.danger,
        onError: LexoraColors.onGold,
      ),
      textTheme: baseText.copyWith(
        displaySmall: serifFont.copyWith(
          fontSize: 32,
          fontWeight: FontWeight.w700,
          color: LexoraColors.obsidian,
          letterSpacing: -0.3,
          height: 1.15,
        ),
        headlineMedium: serifFont.copyWith(
          fontSize: 26,
          fontWeight: FontWeight.w700,
          color: LexoraColors.obsidian,
          height: 1.18,
        ),
        titleLarge: serifFont.copyWith(
          fontSize: 21,
          fontWeight: FontWeight.w700,
          color: LexoraColors.obsidian,
          height: 1.2,
        ),
        titleMedium: GoogleFonts.manrope(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: LexoraColors.obsidian,
        ),
        titleSmall: GoogleFonts.manrope(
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
        labelMedium: GoogleFonts.inter(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: LexoraColors.obsidian,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: LexoraColors.canvas,
        foregroundColor: LexoraColors.obsidian,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: LexoraColors.goldBright),
        titleTextStyle: GoogleFonts.plusJakartaSans(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: LexoraColors.obsidian,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: LexoraColors.surface,
        titleTextStyle: GoogleFonts.plusJakartaSans(
          fontSize: 19,
          fontWeight: FontWeight.w700,
          color: LexoraColors.obsidian,
        ),
        contentTextStyle: GoogleFonts.inter(
          fontSize: 13.5,
          color: LexoraColors.textPrimary,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: LexoraColors.border),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: LexoraColors.surfaceWarm,
        contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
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
          borderSide: const BorderSide(color: LexoraColors.gold, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: LexoraColors.danger),
        ),
        hintStyle: GoogleFonts.inter(fontSize: 13.5, color: LexoraColors.textMuted),
        labelStyle: GoogleFonts.inter(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: LexoraColors.textMuted,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: LexoraColors.gold,
          foregroundColor: LexoraColors.onGold,
          minimumSize: const Size(double.infinity, 50),
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: GoogleFonts.inter(
            fontSize: 14.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.1,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: LexoraColors.goldBright,
          backgroundColor: Colors.transparent,
          minimumSize: const Size(double.infinity, 50),
          side: BorderSide(color: LexoraColors.gold.withValues(alpha: 0.55), width: 1.2),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: GoogleFonts.inter(fontSize: 14.5, fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: LexoraColors.goldBright,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: LexoraColors.surfaceWarm,
        selectedColor: LexoraColors.gold,
        labelStyle: GoogleFonts.inter(fontSize: 12.5, color: LexoraColors.textPrimary),
        secondaryLabelStyle: GoogleFonts.inter(
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
          color: LexoraColors.onGold,
        ),
        side: const BorderSide(color: LexoraColors.border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      checkboxTheme: CheckboxThemeData(
        checkColor: WidgetStateProperty.all(LexoraColors.onGold),
        fillColor: WidgetStateProperty.resolveWith((s) =>
            s.contains(WidgetState.selected) ? LexoraColors.gold : Colors.transparent),
        side: const BorderSide(color: LexoraColors.textMuted, width: 1.4),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.all(LexoraColors.onGold),
        trackColor: WidgetStateProperty.resolveWith((states) =>
            states.contains(WidgetState.selected)
                ? LexoraColors.gold
                : const Color(0xFF2E3746)),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
      dividerTheme: const DividerThemeData(
        color: LexoraColors.border,
        thickness: 1,
        space: 1,
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: LexoraColors.surface,
        textStyle: GoogleFonts.inter(color: LexoraColors.textPrimary),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: LexoraColors.border),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: LexoraColors.surface,
        modalBackgroundColor: LexoraColors.surface,
      ),
      listTileTheme: const ListTileThemeData(
        textColor: LexoraColors.textPrimary,
        iconColor: LexoraColors.goldBright,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: LexoraColors.surfaceWarm,
        contentTextStyle: GoogleFonts.inter(color: LexoraColors.obsidian, fontSize: 13.5),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: LexoraColors.gold.withValues(alpha: 0.45)),
        ),
      ),
    );
  }
}
