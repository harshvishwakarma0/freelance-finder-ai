import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // Light mode
  static const Color background = Color(0xFFFFFFFF);
  static const Color foreground = Color(0xFF000000);
  static const Color accent = Color(0xFFD946EF);
  static const Color accentLight = Color(0xFFF0ABFC);
  static const Color muted = Color(0xFF737373);
  static const Color mutedBg = Color(0xFFF5F5F5);
  static const Color border = Color(0xFF000000);
  static const Color gridLine = Color(0x0D000000);
  static const Color success = Color(0xFF22C55E);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color cardBg = Color(0xFFFAFAFA);

  // Dark mode
  static const Color darkBackground = Color(0xFF0A0A0A);
  static const Color darkForeground = Color(0xFFFFFFFF);
  static const Color darkMuted = Color(0xFF8C8C8C);
  static const Color darkMutedBg = Color(0xFF1A1A1A);
  static const Color darkBorder = Color(0xFF2A2A2A);
  static const Color darkCardBg = Color(0xFF111111);
}

class AppTextStyles {
  static TextStyle h1({Color color = AppColors.foreground}) =>
      GoogleFonts.inter(
        fontSize: 64,
        fontWeight: FontWeight.w800,
        letterSpacing: -3,
        height: 1.0,
        color: color,
      );

  static TextStyle h2({Color color = AppColors.foreground}) =>
      GoogleFonts.inter(
        fontSize: 40,
        fontWeight: FontWeight.w800,
        letterSpacing: -1,
        height: 1.1,
        color: color,
      );

  static TextStyle h3({Color color = AppColors.foreground}) =>
      GoogleFonts.inter(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
        color: color,
      );

  static TextStyle body({Color color = AppColors.foreground}) =>
      GoogleFonts.inter(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        height: 1.6,
        color: color,
      );

  static TextStyle nav({Color color = AppColors.foreground}) =>
      GoogleFonts.inter(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        letterSpacing: 1.5,
        color: color,
      );

  static TextStyle label({Color color = AppColors.muted}) =>
      GoogleFonts.inter(
        fontSize: 10,
        fontWeight: FontWeight.w600,
        letterSpacing: 2.0,
        color: color,
      );

  static TextStyle statNumber({Color color = AppColors.foreground}) =>
      GoogleFonts.inter(
        fontSize: 32,
        fontWeight: FontWeight.w800,
        letterSpacing: -1,
        color: color,
      );

  static TextStyle small({Color color = AppColors.muted}) =>
      GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: color,
      );
}

ThemeData buildLightTheme() {
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: const ColorScheme.light(
      primary: AppColors.foreground,
      secondary: AppColors.accent,
      surface: AppColors.background,
      onPrimary: AppColors.background,
      onSurface: AppColors.foreground,
      error: AppColors.error,
    ),
    scaffoldBackgroundColor: AppColors.background,
    textTheme: GoogleFonts.interTextTheme(),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.background,
      elevation: 0,
      iconTheme: IconThemeData(color: AppColors.foreground),
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(
        borderRadius: BorderRadius.zero,
        borderSide: const BorderSide(color: AppColors.border, width: 2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.zero,
        borderSide: const BorderSide(color: AppColors.foreground, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.foreground,
        foregroundColor: AppColors.background,
        elevation: 0,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        textStyle: GoogleFonts.inter(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.5,
        ),
      ),
    ),
  );
}

ThemeData buildDarkTheme() {
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.darkForeground,
      secondary: AppColors.accent,
      surface: AppColors.darkBackground,
      onPrimary: AppColors.darkBackground,
      onSurface: AppColors.darkForeground,
      error: AppColors.error,
    ),
    scaffoldBackgroundColor: AppColors.darkBackground,
    textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.darkBackground,
      elevation: 0,
      iconTheme: IconThemeData(color: AppColors.darkForeground),
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(
        borderRadius: BorderRadius.zero,
        borderSide: const BorderSide(color: AppColors.darkBorder, width: 2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.zero,
        borderSide: const BorderSide(color: AppColors.darkForeground, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.darkForeground,
        foregroundColor: AppColors.darkBackground,
        elevation: 0,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        textStyle: GoogleFonts.inter(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.5,
        ),
      ),
    ),
  );
}

// Helper: get color based on theme
Color bg(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
        ? AppColors.darkBackground
        : AppColors.background;

Color fg(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
        ? AppColors.darkForeground
        : AppColors.foreground;

Color borderColor(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
        ? AppColors.darkBorder
        : AppColors.border;

Color mutedColor(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
        ? AppColors.darkMuted
        : AppColors.muted;

Color cardColor(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
        ? AppColors.darkCardBg
        : AppColors.cardBg;

// Keep backward compatibility
ThemeData buildAppTheme() => buildLightTheme();
