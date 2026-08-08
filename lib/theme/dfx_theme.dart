import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'dfx_colors.dart';
import 'dfx_spacing.dart';

// ============================================================================
// DFX SOLUTION — CENTRALIZED THEME
// ============================================================================
// Single ThemeData for the app. Governs default styling for AppBar, bottom
// navigation, buttons, text fields, and cards so any screen using Material's
// default widgets (rather than a hand-rolled Container) picks up consistent
// DFX Solution branding automatically.
class DFXTheme {
  static ThemeData light() {
    final base = ThemeData.light(useMaterial3: true);
    final textTheme = GoogleFonts.interTextTheme(base.textTheme).copyWith(
      headlineSmall: GoogleFonts.inter(
          fontSize: 22, fontWeight: FontWeight.bold, color: DFXColors.navy),
      titleLarge: GoogleFonts.inter(
          fontSize: 18, fontWeight: FontWeight.bold, color: DFXColors.navy),
      titleMedium: GoogleFonts.inter(
          fontSize: 15, fontWeight: FontWeight.w600, color: DFXColors.navy),
      bodyLarge: GoogleFonts.inter(fontSize: 15, color: DFXColors.navy),
      bodyMedium: GoogleFonts.inter(fontSize: 13, color: DFXColors.slate),
      labelLarge: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600),
    );

    return base.copyWith(
      scaffoldBackgroundColor: DFXColors.surface,
      textTheme: textTheme,
      primaryColor: DFXColors.navy,
      colorScheme: base.colorScheme.copyWith(
        primary: DFXColors.navy,
        secondary: DFXColors.blue,
        surface: DFXColors.white,
        error: DFXColors.danger,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: DFXColors.white,
        foregroundColor: DFXColors.navy,
        elevation: 0.5,
        centerTitle: false,
        titleTextStyle: GoogleFonts.inter(
            fontSize: 16, fontWeight: FontWeight.bold, color: DFXColors.navy),
        iconTheme: const IconThemeData(color: DFXColors.navy),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: DFXColors.white,
        selectedItemColor: DFXColors.blue,
        unselectedItemColor: DFXColors.slate,
        type: BottomNavigationBarType.fixed,
        selectedLabelStyle: TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
        unselectedLabelStyle: TextStyle(fontSize: 10),
      ),
      cardTheme: CardThemeData(
        color: DFXColors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DFXRadius.lg),
          side: const BorderSide(color: DFXColors.border),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: DFXColors.blue,
          foregroundColor: DFXColors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(DFXRadius.md),
          ),
          textStyle: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.bold),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: DFXColors.navy,
          side: const BorderSide(color: DFXColors.border, width: 1.5),
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(DFXRadius.md),
          ),
          textStyle: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.bold),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: DFXColors.blue,
          textStyle: GoogleFonts.inter(fontWeight: FontWeight.bold),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: DFXColors.surface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DFXRadius.md),
          borderSide: const BorderSide(color: DFXColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DFXRadius.md),
          borderSide: const BorderSide(color: DFXColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DFXRadius.md),
          borderSide: const BorderSide(color: DFXColors.blue, width: 1.5),
        ),
        hintStyle: GoogleFonts.inter(color: DFXColors.slate),
      ),
      dividerTheme: const DividerThemeData(color: DFXColors.border, thickness: 1),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: DFXColors.navy,
        contentTextStyle: GoogleFonts.inter(color: DFXColors.white),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DFXRadius.sm),
        ),
      ),
    );
  }
}
