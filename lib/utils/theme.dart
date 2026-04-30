import 'package:flutter/material.dart';

/// Light theme configuration with purple tints and clean minimalistic style.
ThemeData buildLightTheme() {
  const purple = Color(0xFF6B46C1);
  const purpleLight = Color(0xFF8B5CF6);
  const purpleDark = Color(0xFF553C9A);
  const background = Color(0xFFFAFAFA);
  const surface = Color(0xFFFFFFFF);
  const onSurface = Color(0xFF1A1A1A);

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: const ColorScheme.light(
      primary: purple,
      onPrimary: Colors.white,
      secondary: purpleLight,
      onSecondary: Colors.white,
      surface: surface,
      onSurface: onSurface,
      error: Color(0xFFDC2626),
    ),
    scaffoldBackgroundColor: background,
    cardColor: surface,
    appBarTheme: const AppBarTheme(
      backgroundColor: surface,
      foregroundColor: onSurface,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: onSurface,
      ),
    ),
    cardTheme: CardThemeData(
      color: surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: purple,
        foregroundColor: Colors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: purple,
        side: const BorderSide(color: purple, width: 1.5),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: purple,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
      ),
    ),
    textTheme: const TextTheme(
      headlineLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.w700, color: onSurface),
      headlineMedium: TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: onSurface),
      titleLarge: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: onSurface),
      titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: onSurface),
      bodyLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w400, color: onSurface),
      bodyMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: onSurface),
      bodySmall: TextStyle(fontSize: 12, fontWeight: FontWeight.w400, color: Colors.grey),
    ),
  );
}

/// Dark theme configuration with purple tints and clean minimalistic style.
ThemeData buildDarkTheme() {
  const purple = Color(0xFF8B5CF6);
  const purpleLight = Color(0xFFA78BFA);
  const purpleDark = Color(0xFF6B46C1);
  const background = Color(0xFF0F0F0F);
  const surface = Color(0xFF1A1A1A);
  const onSurface = Color(0xFFE5E5E5);

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: const ColorScheme.dark(
      primary: purple,
      onPrimary: Colors.white,
      secondary: purpleLight,
      onSecondary: Colors.white,
      surface: surface,
      onSurface: onSurface,
      error: Color(0xFFEF4444),
    ),
    scaffoldBackgroundColor: background,
    cardColor: surface,
    appBarTheme: const AppBarTheme(
      backgroundColor: surface,
      foregroundColor: onSurface,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: onSurface,
      ),
    ),
    cardTheme: CardThemeData(
      color: surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade800),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: purple,
        foregroundColor: Colors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: purpleLight,
        side: const BorderSide(color: purpleLight, width: 1.5),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: purpleLight,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
      ),
    ),
    textTheme: const TextTheme(
      headlineLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.w700, color: onSurface),
      headlineMedium: TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: onSurface),
      titleLarge: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: onSurface),
      titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: onSurface),
      bodyLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w400, color: onSurface),
      bodyMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: onSurface),
      bodySmall: TextStyle(fontSize: 12, fontWeight: FontWeight.w400, color: Colors.grey),
    ),
  );
}
