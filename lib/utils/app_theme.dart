import 'package:flutter/material.dart';

/// Colour is functional: green = success/income, red = error/expense,
/// amber = warning. Everything else is ink, paper and grey.
class AppTheme {
  AppTheme._();

  static const Color primary = Color(0xFF3A8F54);
  static const Color error = Color(0xFFBF4424);
  static const Color warning = Color(0xFFB58614);
  static const Color background = Color(0xFFFAFAFA);
  static const Color ink = Color(0xFF0A0A0A);
  static const double radius = 12;
  static const double maxFormWidth = 420;

  static ThemeData get light => _build(Brightness.light);
  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final surface = isDark ? const Color(0xFF151515) : Colors.white;
    final page = isDark ? ink : background;
    final text = isDark ? const Color(0xFFFAFAFA) : ink;
    final outline = isDark ? const Color(0xFF2E2E2E) : const Color(0xFFE4E4E4);

    final scheme = ColorScheme.fromSeed(
      seedColor: primary,
      brightness: brightness,
    ).copyWith(
      primary: isDark ? const Color(0xFF5DB777) : primary,
      onPrimary: isDark ? ink : Colors.white,
      error: isDark ? const Color(0xFFE0714F) : error,
      surface: surface,
      onSurface: text,
      outlineVariant: outline,
    );

    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
    );
    final inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(radius),
      borderSide: BorderSide(color: outline),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: page,
      appBarTheme: AppBarTheme(
        backgroundColor: page,
        foregroundColor: text,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: text,
          fontSize: 22,
          fontWeight: FontWeight.w700,
        ),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 0),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius * 1.25),
          side: BorderSide(color: outline),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        elevation: 0,
        height: 68,
        indicatorColor: scheme.primary.withValues(alpha: 0.16),
        labelTextStyle: WidgetStatePropertyAll(
          TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: text),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: inputBorder,
        enabledBorder: inputBorder,
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
        filled: true,
        fillColor: surface,
      ),
      chipTheme: ChipThemeData(
        shape: StadiumBorder(side: BorderSide(color: outline)),
        backgroundColor: surface,
        selectedColor: scheme.primary.withValues(alpha: 0.16),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        elevation: 2,
        shape: shape,
      ),
      dividerTheme: DividerThemeData(color: outline, space: 1),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        linearTrackColor: outline,
        borderRadius: BorderRadius.circular(4),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: shape,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          shape: shape,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: scheme.primary),
      ),
    );
  }
}
