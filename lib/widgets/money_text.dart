import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_typography.dart';

/// Format Rupiah penuh, mis. `Rp18.000.000`.
String rupiah(num value) => NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp',
      decimalDigits: 0,
    ).format(value);

/// Format Rupiah ringkas untuk kartu & hero, mis. `Rp18,4 jt`.
/// Hanya untuk tampilan — nilai asli tetap dihitung dengan angka penuh.
String rupiahCompact(num value) {
  final negative = value < 0;
  final abs = value.abs();
  String hasil;
  if (abs >= 1000000000) {
    hasil = 'Rp${_satuDesimal(abs / 1000000000)} M';
  } else if (abs >= 1000000) {
    hasil = 'Rp${_satuDesimal(abs / 1000000)} jt';
  } else if (abs >= 1000) {
    hasil = 'Rp${(abs / 1000).round()} rb';
  } else {
    hasil = rupiah(abs);
  }
  return negative ? '-$hasil' : hasil;
}

String _satuDesimal(double value) {
  var teks = value.toStringAsFixed(1);
  if (teks.endsWith('.0')) {
    teks = teks.substring(0, teks.length - 2);
  }
  return teks.replaceAll('.', ',');
}

/// Format persentase satu desimal, mis. `24,5%`.
String formatPersen(double value) => '${_satuDesimal(value)}%';

/// Menampilkan nominal rupiah penuh dengan gaya tabular (digit sejajar).
class MoneyText extends StatelessWidget {
  final num value;
  final TextStyle? style;
  const MoneyText(this.value, {super.key, this.style});

  @override
  Widget build(BuildContext context) => Text(
        rupiah(value),
        style: (style ?? const TextStyle()).copyWith(
          fontFeatures: AppTypography.tabularFigures,
        ),
      );
}
