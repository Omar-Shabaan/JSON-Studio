import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

abstract final class AppColors {
  static const background = Color(0xFF0B0D14);
  static const surface = Color(0xFF12151F);
  static const border = Color(0xFF232838);
  static const accent = Color(0xFF3ECDCA);
  static const text = Color(0xFFEDEFF7);
  static const muted = Color(0xFF9AA1B5);
  static const key = Color(0xFF3ECDCA);
  static const string = Color(0xFF7DD3FC);
  static const number = Color(0xFFFCD34D);
  static const boolean = Color(0xFFADEDA1);
  static const object = Color(0xFF6EE7B7);
  static const array = Color(0xFFFDA4AF);
  static const error = Color(0xFFFF6B81);
}

final TextStyle _mono = GoogleFonts.jetBrainsMono(height: 1.5);

/// Cached base style: tree rows and code lines call this very often.
TextStyle mono({Color? color, double size = 13}) =>
    _mono.copyWith(color: color, fontSize: size);

ThemeData buildTheme() {
  final base = ThemeData(
    brightness: Brightness.dark,
    colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF08BDBA), brightness: Brightness.dark)
        .copyWith(
            primary: AppColors.accent,
            onPrimary: AppColors.background,
            surface: AppColors.background,
            onSurface: AppColors.text,
            outlineVariant: AppColors.border),
    scaffoldBackgroundColor: AppColors.background,
  );
  final round =
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(10));
  return base.copyWith(
    filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
            shape: round, minimumSize: const Size(0, 46))),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.background,
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none),
    ),
    snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating, width: 320),
  );
}
