import 'package:flutter/material.dart';
import 'package:mobile/features/pages/colors.dart';

class AppTheme {
  AppTheme._();

  // ألوان إضافية خاصة بالوضع الليلي (مبنية على هوية التطبيق)
  static const Color darkBackgroundTop = Color(0xFF121719);
  static const Color darkBackgroundMid = Color(0xFF192124);
  static const Color darkBackgroundBottom = Color(0xFF202A2E);

  static const Color darkSurface = Color(0xFF1D2629);
  static const Color darkSurfaceElevated = Color(0xFF263236);
  static const Color darkBorder = Color(0xFF36454A);
  static const Color darkTextPrimary = Color(0xFFEAF1F1);
  static const Color darkTextSecondary = Color(0xFFA6B6B8);
  static const Color darkAccent = Color(0xFF7CA5A6);

  // ألوان الوضع الفاتح (مستمدة من MyColors)
  static const Color lightTextPrimary = Color(0xFF22252A);
  static const Color lightSurface = Colors.white;

  static ThemeData get lightTheme {
    const ColorScheme colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: MyColors.basicColor,
      onPrimary: Colors.white,
      secondary: MyColors.color5,
      onSecondary: lightTextPrimary,
      error: Color(0xFFB3261E),
      onError: Colors.white,
      surface: lightSurface,
      onSurface: lightTextPrimary,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: MyColors.color3,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: lightTextPrimary,
        elevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: lightSurface,
        hintStyle: const TextStyle(color: MyColors.hintColor),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: MyColors.color4),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: MyColors.color4),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: MyColors.basicColor, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: MyColors.basicColor,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }

  static ThemeData get darkTheme {
    const ColorScheme colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: darkAccent,
      onPrimary: darkBackgroundTop,
      secondary: MyColors.basicColor,
      onSecondary: darkTextPrimary,
      error: Color(0xFFF2B8B5),
      onError: Color(0xFF601410),
      surface: darkSurface,
      onSurface: darkTextPrimary,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: darkBackgroundTop,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: darkTextPrimary,
        elevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: darkSurfaceElevated,
        hintStyle: const TextStyle(color: darkTextSecondary),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: darkBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: darkBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: darkAccent, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: darkAccent,
          foregroundColor: darkBackgroundTop,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }

  static List<Color> pageGradientColors(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    if (isDark) {
      return const [
        darkBackgroundTop,
        darkBackgroundMid,
        darkBackgroundBottom,
      ];
    }
    return const [
      MyColors.color4,
      MyColors.color3,
      MyColors.color1,
    ];
  }
}