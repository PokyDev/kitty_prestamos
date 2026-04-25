import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const accent = Color(0xFFCC2936);
  static const accentDim = Color(0x1ACC2936);
  static const gold = Color(0xFFC9A84C);
  static const dark = Color(0xFF1A1614);

  // Light
  static const bgLight = Color(0xFFF7F5F0);
  static const cardLight = Color(0xFFFFFFFF);
  static const textLight = Color(0xFF1A1614);
  static const mutedLight = Color(0xFF7A7060);
  static const borderLight = Color(0xFFE8E2D8);

  // Dark
  static const bgDark = Color(0xFF1A1614);
  static const cardDark = Color(0xFF232018);
  static const textDark = Color(0xFFF0EDE8);
  static const mutedDark = Color(0xFF9A8E7E);
  static const borderDark = Color(0xFF302C28);

  // Status
  static const paid = Color(0xFF16A34A);
  static const paidBg = Color(0x1A16A34A);
  static const paidBorder = Color(0x4016A34A);
  static const warning = Color(0xFFD97706);
  static const warningBg = Color(0x1AD97706);
  static const warningBorder = Color(0x40D97706);
  static const critical = Color(0xFFCC2936);
  static const criticalBg = Color(0x1ACC2936);
  static const criticalBorder = Color(0x40CC2936);
  static const active = Color(0xFF3B82F6);
  static const activeBg = Color(0x1A3B82F6);
  static const activeBorder = Color(0x403B82F6);
}

TextTheme _buildTextTheme(Color textColor) {
  return GoogleFonts.dmSansTextTheme().copyWith(
    displayLarge: GoogleFonts.dmSans(fontSize: 28, fontWeight: FontWeight.w700, color: textColor),
    displayMedium: GoogleFonts.dmSans(fontSize: 22, fontWeight: FontWeight.w700, color: textColor),
    headlineMedium: GoogleFonts.dmSans(fontSize: 19, fontWeight: FontWeight.w700, color: textColor),
    titleLarge: GoogleFonts.dmSans(fontSize: 16, fontWeight: FontWeight.w600, color: textColor),
    titleMedium: GoogleFonts.dmSans(fontSize: 14, fontWeight: FontWeight.w500, color: textColor),
    bodyLarge: GoogleFonts.dmSans(fontSize: 14, fontWeight: FontWeight.w400, color: textColor),
    bodyMedium: GoogleFonts.dmSans(fontSize: 13, fontWeight: FontWeight.w400, color: textColor),
    bodySmall: GoogleFonts.dmSans(fontSize: 12, fontWeight: FontWeight.w400, color: textColor),
    labelSmall: GoogleFonts.dmSans(fontSize: 10, fontWeight: FontWeight.w500, color: textColor),
  );
}

ThemeData lightTheme() {
  return ThemeData(
    brightness: Brightness.light,
    scaffoldBackgroundColor: AppColors.bgLight,
    colorScheme: const ColorScheme.light(
      primary: AppColors.accent,
      surface: AppColors.cardLight,
      onSurface: AppColors.textLight,
    ),
    textTheme: _buildTextTheme(AppColors.textLight),
    cardTheme: const CardThemeData(
      color: AppColors.cardLight,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(14)),
        side: BorderSide(color: AppColors.borderLight),
      ),
    ),
    dividerColor: AppColors.borderLight,
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.bgLight,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.borderLight, width: 1.5),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.borderLight, width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: AppColors.cardLight,
      selectedItemColor: AppColors.accent,
      unselectedItemColor: AppColors.mutedLight,
      elevation: 0,
    ),
  );
}

ThemeData darkTheme() {
  return ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.bgDark,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.accent,
      surface: AppColors.cardDark,
      onSurface: AppColors.textDark,
    ),
    textTheme: _buildTextTheme(AppColors.textDark),
    cardTheme: const CardThemeData(
      color: AppColors.cardDark,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(14)),
        side: BorderSide(color: AppColors.borderDark),
      ),
    ),
    dividerColor: AppColors.borderDark,
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.bgDark,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.borderDark, width: 1.5),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.borderDark, width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: AppColors.cardDark,
      selectedItemColor: AppColors.accent,
      unselectedItemColor: AppColors.mutedDark,
      elevation: 0,
    ),
  );
}
