import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

enum AppColorTheme {
  olive,
  navy,
  candyRed,
  teal,
  purple,
}

extension AppColorThemeExtension on AppColorTheme {
  Color get color {
    switch (this) {
      case AppColorTheme.olive:
        return const Color(0xFF556B2F);
      case AppColorTheme.navy:
        return const Color(0xFF2C3E50); // Navy Blue
      case AppColorTheme.candyRed:
        return const Color(0xFFE74C3C); // Candy Red
      case AppColorTheme.teal:
        return const Color(0xFF16A085);
      case AppColorTheme.purple:
        return const Color(0xFF8E44AD);
    }
  }

  String get label {
    switch (this) {
      case AppColorTheme.olive:
        return 'Olive Green';
      case AppColorTheme.navy:
        return 'Navy Blue';
      case AppColorTheme.candyRed:
        return 'Candy Red';
      case AppColorTheme.teal:
        return 'Teal';
      case AppColorTheme.purple:
        return 'Purple';
    }
  }
}

class AppColors {
  // Light Theme Colors
  static const cream = Color(0xFFFDFCF4);
  static const pastelRed = Color(0xFFFFB7B2);
  static const pastelGreen = Color(0xFFB2D8B2);
  static const textDark = Color(0xFF2D312F);
  static const textLight = Color(0xFFFDFCF4);

  // Dark Theme Colors
  static const darkBackground = Color(0xFF121212);
  static const darkSurface = Color(0xFF252525);
  static const darkText = Color(0xFFE2E2E2);
}

ThemeData buildAppTheme(AppColorTheme theme) {
  final primaryColor = theme.color;
  final colorScheme = ColorScheme.fromSeed(
    seedColor: primaryColor,
    surface: AppColors.cream,
    onSurface: AppColors.textDark,
    primary: primaryColor,
    onPrimary: AppColors.textLight,
    secondary: primaryColor.withOpacity(0.8),
    onSecondary: AppColors.textDark,
    tertiary: AppColors.pastelRed,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: AppColors.cream,
    textTheme: GoogleFonts.outfitTextTheme().copyWith(
      displayLarge: GoogleFonts.outfit(
        fontSize: 72,
        fontWeight: FontWeight.w300,
        color: AppColors.textDark,
      ),
      headlineMedium: GoogleFonts.outfit(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        color: AppColors.textDark,
      ),
      titleMedium: GoogleFonts.outfit(
        fontSize: 18,
        fontWeight: FontWeight.w500,
        color: AppColors.textDark,
      ),
      bodyLarge: GoogleFonts.outfit(
        fontSize: 16,
        color: AppColors.textDark,
      ),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.cream,
      foregroundColor: AppColors.textDark,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: GoogleFonts.outfit(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: AppColors.textDark,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: primaryColor,
        foregroundColor: AppColors.textLight,
        elevation: 2,
        shadowColor: primaryColor.withOpacity(0.4),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
      ),
    ),
    cardTheme: CardTheme(
      color: AppColors.cream,
      elevation: 2,
      shadowColor: Colors.black.withOpacity(0.05),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      margin: EdgeInsets.zero,
    ).data,
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: AppColors.cream,
      selectedItemColor: primaryColor,
      unselectedItemColor: Colors.grey.shade400,
      elevation: 8,
      type: BottomNavigationBarType.fixed,
      showSelectedLabels: true,
      showUnselectedLabels: true,
    ),
  );
}

ThemeData buildDarkTheme(AppColorTheme theme) {
  final primaryColor = theme.color;
  final colorScheme = ColorScheme.fromSeed(
    seedColor: primaryColor,
    brightness: Brightness.dark,
    surface: AppColors.darkBackground,
    onSurface: AppColors.darkText,
    primary: primaryColor,
    onPrimary: Colors.white,
    secondary: primaryColor.withOpacity(0.8),
    onSecondary: AppColors.darkText,
    tertiary: AppColors.pastelRed,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: AppColors.darkBackground,
    textTheme: GoogleFonts.outfitTextTheme(ThemeData.dark().textTheme).copyWith(
      displayLarge: GoogleFonts.outfit(
        fontSize: 72,
        fontWeight: FontWeight.w300,
        color: AppColors.darkText,
      ),
      headlineMedium: GoogleFonts.outfit(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        color: AppColors.darkText,
      ),
      titleMedium: GoogleFonts.outfit(
        fontSize: 18,
        fontWeight: FontWeight.w500,
        color: AppColors.darkText,
      ),
      bodyLarge: GoogleFonts.outfit(
        fontSize: 16,
        color: AppColors.darkText,
      ),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.darkBackground,
      foregroundColor: AppColors.darkText,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: GoogleFonts.outfit(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: AppColors.darkText,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 2,
        shadowColor: Colors.black.withOpacity(0.4),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
      ),
    ),
    cardTheme: CardTheme(
      color: AppColors.darkSurface,
      elevation: 2,
      shadowColor: Colors.black.withOpacity(0.2),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      margin: EdgeInsets.zero,
    ).data,
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: AppColors.darkSurface,
      selectedItemColor: primaryColor,
      unselectedItemColor: Colors.grey.shade600,
      elevation: 8,
      type: BottomNavigationBarType.fixed,
      showSelectedLabels: true,
      showUnselectedLabels: true,
    ),
  );
}
