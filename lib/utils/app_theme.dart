// lib/utils/app_theme.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // ── Brand Colors ────────────────────────────────────────
  static const primary       = Color(0xFF0D7377);
  static const primaryDark   = Color(0xFF085558);
  static const primaryLight  = Color(0xFF14A085);
  static const primaryBg     = Color(0xFFE0F5F3);

  static const secondary     = Color(0xFFF4A637);
  static const secondaryDark = Color(0xFFD4851A);
  static const secondaryBg   = Color(0xFFFFF3D9);

  static const bgPage        = Color(0xFFF0F7F7);
  static const bgCard        = Color(0xFFFFFFFF);
  static const bgElevated    = Color(0xFFF8FFFE);

  static const textPrimary   = Color(0xFF1A2E2E);
  static const textSecondary = Color(0xFF4A6A6A);
  static const textHint      = Color(0xFF8AACAC);

  static const divider       = Color(0xFFE0EEEE);
  static const border        = Color(0xFFC8E0E0);

  static const success       = Color(0xFF27AE60);
  static const successBg     = Color(0xFFE8F8EF);
  static const error         = Color(0xFFE74C3C);
  static const errorBg       = Color(0xFFFDECEB);
  static const warning       = Color(0xFFF39C12);
  static const warningBg     = Color(0xFFFEF5E7);
  static const infoBg        = Color(0xFFEBF5FB);

  static const List<Color> groupColors = [
    Color(0xFF0D7377), Color(0xFF8E44AD), Color(0xFFE74C3C),
    Color(0xFFF4A637), Color(0xFF27AE60), Color(0xFF2980B9),
    Color(0xFFD35400), Color(0xFF16A085),
  ];

  // ── Typography ───────────────────────────────────────────
  static TextTheme get textTheme => GoogleFonts.nunitoTextTheme(
    const TextTheme(
      displayLarge:  TextStyle(fontSize: 32, fontWeight: FontWeight.w700, color: textPrimary, letterSpacing: -0.5),
      displayMedium: TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: textPrimary),
      displaySmall:  TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: textPrimary),
      headlineMedium:TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: textPrimary),
      headlineSmall: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: textPrimary),
      titleLarge:    TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: textPrimary),
      titleMedium:   TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: textPrimary),
      titleSmall:    TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: textSecondary),
      bodyLarge:     TextStyle(fontSize: 15, fontWeight: FontWeight.w400, color: textPrimary, height: 1.6),
      bodyMedium:    TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: textSecondary, height: 1.5),
      bodySmall:     TextStyle(fontSize: 13, fontWeight: FontWeight.w400, color: textHint),
      labelLarge:    TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.white, letterSpacing: 0.3),
      labelMedium:   TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: textSecondary),
      labelSmall:    TextStyle(fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 0.5),
    ),
  );

  // ── Theme Data ───────────────────────────────────────────
  static ThemeData get theme => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: primary,
      primary: primary,
      secondary: secondary,
      surface: bgCard,
      background: bgPage,
      onPrimary: Colors.white,
      onSecondary: textPrimary,
      onSurface: textPrimary,
    ),
    scaffoldBackgroundColor: bgPage,
    textTheme: textTheme,
    appBarTheme: AppBarTheme(
      backgroundColor: primary,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: false,
      systemOverlayStyle: SystemUiOverlayStyle.light,
      titleTextStyle: GoogleFonts.nunito(
        fontSize: 20, fontWeight: FontWeight.w700,
        color: Colors.white, letterSpacing: 0.2,
      ),
    ),
    cardTheme: CardTheme(
      color: bgCard,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: divider, width: 1),
      ),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        elevation: 0,
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: GoogleFonts.nunito(fontSize: 15, fontWeight: FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: primary,
        side: const BorderSide(color: primary, width: 1.5),
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: GoogleFonts.nunito(fontSize: 15, fontWeight: FontWeight.w600),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: primary,
        textStyle: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w600),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: bgElevated,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: primary, width: 2),
      ),
      hintStyle: GoogleFonts.nunito(fontSize: 14, color: textHint),
      labelStyle: GoogleFonts.nunito(fontSize: 14, color: textSecondary),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: primaryBg,
      labelStyle: GoogleFonts.nunito(fontSize: 13, color: primary, fontWeight: FontWeight.w600),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      side: const BorderSide(color: Colors.transparent),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: secondary,
      foregroundColor: textPrimary,
      elevation: 4,
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: bgCard,
      selectedItemColor: primary,
      unselectedItemColor: textHint,
      selectedLabelStyle: GoogleFonts.nunito(fontSize: 11, fontWeight: FontWeight.w600),
      unselectedLabelStyle: GoogleFonts.nunito(fontSize: 11),
      type: BottomNavigationBarType.fixed,
      elevation: 16,
    ),
    dividerTheme: const DividerThemeData(color: divider, thickness: 1, space: 1),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      backgroundColor: textPrimary,
      contentTextStyle: GoogleFonts.nunito(fontSize: 14, color: Colors.white),
    ),
    dialogTheme: DialogTheme(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: bgCard,
      titleTextStyle: GoogleFonts.nunito(fontSize: 18, fontWeight: FontWeight.w700, color: textPrimary),
      contentTextStyle: GoogleFonts.nunito(fontSize: 14, color: textSecondary),
    ),
  );
}

// ── Helper extensions ────────────────────────────────────────────
extension BuildContextExt on BuildContext {
  TextTheme get textTheme => Theme.of(this).textTheme;
  ColorScheme get colors => Theme.of(this).colorScheme;
  void showSnack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(this).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: isError ? AppTheme.error : AppTheme.primary,
    ));
  }
}
