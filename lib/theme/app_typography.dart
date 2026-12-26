import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Tipografi BIKELY.
///
/// - [display] (Barlow Condensed): heading, angka hero, judul layar.
/// - [body] (Barlow): isi, label, tombol, input.
abstract final class AppTypography {
  static const String display = 'BarlowCondensed';
  static const String body = 'Barlow';

  /// Label kecil uppercase di atas judul section (mis. "RINGKASAN HARI INI").
  static const TextStyle overline = TextStyle(
    fontFamily: body,
    fontSize: 11,
    fontWeight: FontWeight.w600,
    letterSpacing: 1.4,
    height: 1.3,
    color: AppColors.primary,
  );

  /// Angka harga / statistik agar digit sejajar.
  static const List<FontFeature> tabularFigures = [FontFeature.tabularFigures()];

  static TextTheme textTheme() {
    const base = TextTheme(
      displayLarge: TextStyle(
        fontFamily: display,
        fontSize: 40,
        fontWeight: FontWeight.w700,
        height: 1.05,
        letterSpacing: 0.2,
      ),
      displayMedium: TextStyle(
        fontFamily: display,
        fontSize: 34,
        fontWeight: FontWeight.w700,
        height: 1.08,
      ),
      displaySmall: TextStyle(
        fontFamily: display,
        fontSize: 28,
        fontWeight: FontWeight.w700,
        height: 1.12,
      ),
      headlineLarge: TextStyle(
        fontFamily: display,
        fontSize: 28,
        fontWeight: FontWeight.w700,
        height: 1.15,
      ),
      headlineMedium: TextStyle(
        fontFamily: display,
        fontSize: 24,
        fontWeight: FontWeight.w700,
        height: 1.2,
      ),
      headlineSmall: TextStyle(
        fontFamily: display,
        fontSize: 20,
        fontWeight: FontWeight.w700,
        height: 1.25,
      ),
      titleLarge: TextStyle(
        fontFamily: body,
        fontSize: 20,
        fontWeight: FontWeight.w600,
        height: 1.3,
      ),
      titleMedium: TextStyle(
        fontFamily: body,
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 1.375,
      ),
      titleSmall: TextStyle(
        fontFamily: body,
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 1.4,
      ),
      bodyLarge: TextStyle(
        fontFamily: body,
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.5,
      ),
      bodyMedium: TextStyle(
        fontFamily: body,
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.45,
      ),
      bodySmall: TextStyle(
        fontFamily: body,
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 1.35,
      ),
      labelLarge: TextStyle(
        fontFamily: body,
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 1.3,
        letterSpacing: 0.1,
      ),
      labelMedium: TextStyle(
        fontFamily: body,
        fontSize: 12,
        fontWeight: FontWeight.w600,
        height: 1.3,
        letterSpacing: 0.2,
      ),
      labelSmall: TextStyle(
        fontFamily: body,
        fontSize: 11,
        fontWeight: FontWeight.w500,
        height: 1.3,
        letterSpacing: 0.3,
      ),
    );
    return base.apply(
      bodyColor: AppColors.textPrimary,
      displayColor: AppColors.textPrimary,
    );
  }
}
