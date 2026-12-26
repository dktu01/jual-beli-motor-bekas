import 'package:material_ui/material_ui.dart';

/// Palet warna BIKELY — dark automotive dengan aksen orange.
///
/// Nilai di sini adalah sumber kebenaran tunggal (single source of truth)
/// untuk seluruh tampilan. Jangan menulis warna hex langsung di screen.
abstract final class AppColors {
  // Latar & permukaan
  static const Color background = Color(0xFF0B0D10);
  static const Color surfaceLowest = Color(0xFF0B0D10);
  static const Color surfaceLow = Color(0xFF101318);
  static const Color surface = Color(0xFF14171C);
  static const Color surfaceHigh = Color(0xFF1B1F26);
  static const Color surfaceHighest = Color(0xFF222833);

  // Garis
  static const Color outline = Color(0xFF2A303A);
  static const Color outlineStrong = Color(0xFF3A4250);

  // Aksen utama
  static const Color primary = Color(0xFFFF6A00);
  static const Color primaryPressed = Color(0xFFE55F00);
  static const Color onPrimary = Color(0xFF0B0D10);
  static const Color primaryContainer = Color(0xFF3A1D08);
  static const Color onPrimaryContainer = Color(0xFFFFB37A);

  // Teks
  static const Color textPrimary = Color(0xFFF4F6F8);
  static const Color textSecondary = Color(0xFFA6AEBB);
  static const Color textMuted = Color(0xFF6F7887);
  static const Color textDisabled = Color(0xFF4A5260);

  // Semantik
  static const Color success = Color(0xFF22C55E);
  static const Color successContainer = Color(0xFF0F2A1B);
  static const Color warning = Color(0xFFFFB020);
  static const Color warningContainer = Color(0xFF33240A);
  static const Color error = Color(0xFFEF4444);
  static const Color errorContainer = Color(0xFF3A1416);
  static const Color onErrorContainer = Color(0xFFFFB4AB);
  static const Color info = Color(0xFF4C9AFF);
  static const Color infoContainer = Color(0xFF12243D);

  // Gradasi kartu hero (highlight orange)
  static const List<Color> heroGradient = [
    Color(0xFF2A1707),
    Color(0xFF1A130C),
  ];
}
