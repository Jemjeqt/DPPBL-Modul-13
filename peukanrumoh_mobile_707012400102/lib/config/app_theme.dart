import 'package:flutter/material.dart';

// Palet Peukan Rumoh: Rimba (hutan), Hijau, Kunyit, Kertas.
class AppColors {
  static const Color rimba = Color(0xFF0F2B26);
  static const Color hijau = Color(0xFF0E7C6B);
  static const Color hijauMuda = Color(0xFFE4F1EC);
  static const Color kunyit = Color(0xFFC98A12);
  static const Color kertas = Color(0xFFFBFCFA);
  static const Color latar = Color(0xFFF2F5F2);
  static const Color tinta = Color(0xFF12201C);
  static const Color abu = Color(0xFF5C6C66);
  static const Color garis = Color(0xFFDDE5E0);
  static const Color merah = Color(0xFFA8231B);
}

class AppTheme {
  static ThemeData get light => _build(Brightness.light);

  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final hijau = isDark ? const Color(0xFF4FBFA8) : AppColors.hijau;
    final kertas = isDark ? const Color(0xFF17211E) : AppColors.kertas;
    final latar = isDark ? const Color(0xFF0E1513) : AppColors.latar;
    final tinta = isDark ? const Color(0xFFE7EFEB) : AppColors.tinta;
    final abu = isDark ? const Color(0xFF9DB0A8) : AppColors.abu;
    final garis = isDark ? const Color(0xFF2C3B36) : AppColors.garis;
    final merah = isDark ? const Color(0xFFF97066) : AppColors.merah;

    OutlineInputBorder border(Color color, [double width = 1]) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: color, width: width),
      );
    }

    final bentukLuwes = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(28),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        brightness: brightness,
        seedColor: hijau,
        primary: hijau,
        surface: kertas,
        error: merah,
      ),
      scaffoldBackgroundColor: latar,
      appBarTheme: AppBarTheme(
        backgroundColor: latar,
        foregroundColor: tinta,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: tinta,
          fontSize: 20,
          fontWeight: FontWeight.w800,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: kertas,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
        labelStyle: TextStyle(color: abu),
        border: border(garis),
        enabledBorder: border(garis),
        focusedBorder: border(hijau, 2),
        errorBorder: border(merah),
        focusedErrorBorder: border(merah, 2),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: hijau,
          foregroundColor: isDark ? latar : Colors.white,
          minimumSize: const Size.fromHeight(54),
          shape: bentukLuwes,
          textStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: hijau,
          minimumSize: const Size.fromHeight(54),
          side: BorderSide(color: hijau, width: 1.5),
          shape: bentukLuwes,
          textStyle: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: hijau,
          textStyle: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: kertas,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w800,
          color: tinta,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: kertas,
        showDragHandle: true,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
      ),
    );
  }
}

/// Warna yang mengikuti mode terang / gelap.
extension AppPalette on BuildContext {
  bool get _isDark => Theme.of(this).brightness == Brightness.dark;
  Color get rimba => AppColors.rimba;
  Color get hijau => _isDark ? const Color(0xFF4FBFA8) : AppColors.hijau;
  Color get hijauMuda =>
      _isDark ? const Color(0xFF1B332D) : AppColors.hijauMuda;
  Color get kunyit => AppColors.kunyit;
  Color get kertas => _isDark ? const Color(0xFF17211E) : AppColors.kertas;
  Color get latar => _isDark ? const Color(0xFF0E1513) : AppColors.latar;
  Color get tinta => _isDark ? const Color(0xFFE7EFEB) : AppColors.tinta;
  Color get abu => _isDark ? const Color(0xFF9DB0A8) : AppColors.abu;
  Color get garis => _isDark ? const Color(0xFF2C3B36) : AppColors.garis;
  Color get merah => _isDark ? const Color(0xFFF97066) : AppColors.merah;
}
