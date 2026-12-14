import 'package:flutter/material.dart';

class AppColors {
  static const Color background = Color(0xFFF5F5F2);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color textDark = Color(0xFF101418);
  static const Color textGrey = Color(0xFF5E666E);
  static const Color line = Color(0xFFD5D7D8);
  static const Color primary = Color(0xFF1F3A5F);
  static const Color danger = Color(0xFFB42318);

  /// Warna kain sampul untuk buku tanpa gambar.
  static const List<Color> coverColors = [
    Color(0xFF1F3A5F),
    Color(0xFF2F4F3E),
    Color(0xFF5B2A3C),
    Color(0xFF3A3A3A),
    Color(0xFF7A5F1E),
    Color(0xFF2B5D6B),
  ];
}

class AppFonts {
  static const String serif = 'serif';
  static const String mono = 'monospace';
}

class AppTheme {
  static ThemeData get light => _build(Brightness.light);

  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final background = isDark ? const Color(0xFF121417) : AppColors.background;
    final surface = isDark ? const Color(0xFF1C2025) : AppColors.surface;
    final textDark = isDark ? const Color(0xFFECEDEE) : AppColors.textDark;
    final textGrey = isDark ? const Color(0xFF9BA3AB) : AppColors.textGrey;
    final line = isDark ? const Color(0xFF343A41) : AppColors.line;
    final primary = isDark ? const Color(0xFF8DB4E8) : AppColors.primary;
    final danger = isDark ? const Color(0xFFF97066) : AppColors.danger;

    UnderlineInputBorder underline(Color color, [double width = 1]) {
      return UnderlineInputBorder(
        borderSide: BorderSide(color: color, width: width),
      );
    }

    final square = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(2),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        brightness: brightness,
        seedColor: primary,
        primary: primary,
        surface: surface,
        error: danger,
      ),
      scaffoldBackgroundColor: background,
      dividerColor: line,
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: textDark,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: AppFonts.serif,
          color: textDark,
          fontSize: 22,
          fontWeight: FontWeight.w700,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: false,
        contentPadding: const EdgeInsets.symmetric(vertical: 12),
        labelStyle: TextStyle(color: textGrey),
        border: underline(textDark),
        enabledBorder: underline(textDark),
        focusedBorder: underline(primary, 2),
        errorBorder: underline(danger),
        focusedErrorBorder: underline(danger, 2),
        errorStyle: TextStyle(color: danger),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: isDark ? background : Colors.white,
          minimumSize: const Size.fromHeight(52),
          shape: square,
          textStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: textDark,
          minimumSize: const Size.fromHeight(52),
          side: BorderSide(color: textDark),
          shape: square,
          textStyle: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primary,
          textStyle: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        titleTextStyle: TextStyle(
          fontFamily: AppFonts.serif,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: textDark,
        ),
      ),
    );
  }
}

/// Warna yang mengikuti mode terang / gelap.
extension AppPalette on BuildContext {
  bool get _isDark => Theme.of(this).brightness == Brightness.dark;
  Color get background =>
      _isDark ? const Color(0xFF121417) : AppColors.background;
  Color get surface => _isDark ? const Color(0xFF1C2025) : AppColors.surface;
  Color get textDark => _isDark ? const Color(0xFFECEDEE) : AppColors.textDark;
  Color get textGrey => _isDark ? const Color(0xFF9BA3AB) : AppColors.textGrey;
  Color get line => _isDark ? const Color(0xFF343A41) : AppColors.line;
  Color get primary => _isDark ? const Color(0xFF8DB4E8) : AppColors.primary;
  Color get danger => _isDark ? const Color(0xFFF97066) : AppColors.danger;
}
