/// Helper format tanggal & angka Indonesia tanpa perlu inisialisasi locale intl.
library;

import 'package:intl/intl.dart';

/// `25000` → `25.000`
String formatAngka(num value) => NumberFormat.decimalPattern('id_ID').format(value);

const List<String> _bulanSingkat = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
  'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
];

const List<String> _bulanPanjang = [
  'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
  'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
];

const List<String> _hari = [
  'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu',
];

/// Parse string ISO-8601 (kolom `date` transaksi) ke waktu lokal.
DateTime? parseIsoDate(String? iso) {
  if (iso == null || iso.isEmpty) return null;
  return DateTime.tryParse(iso)?.toLocal();
}

/// `24 Des 2026`
String formatTanggal(DateTime date) =>
    '${date.day} ${_bulanSingkat[date.month - 1]} ${date.year}';

/// `Rabu, 24 Des 2026`
String formatTanggalLengkap(DateTime date) =>
    '${_hari[date.weekday - 1]}, ${formatTanggal(date)}';

/// `14:20`
String formatJam(DateTime date) =>
    '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';

/// `Rabu, 24 Des 2026 · 14:20`
String formatTanggalJam(DateTime date) =>
    '${formatTanggalLengkap(date)} · ${formatJam(date)}';

/// `Desember 2026`
String formatBulanTahun(DateTime date) =>
    '${_bulanPanjang[date.month - 1]} ${date.year}';

/// `Des` (label sumbu grafik)
String formatBulanSingkat(DateTime date) => _bulanSingkat[date.month - 1];

/// Tanggal relatif: `Hari ini`, `Kemarin`, atau `24 Des 2026`.
String formatTanggalRelatif(DateTime date, {DateTime? now}) {
  final acuan = now ?? DateTime.now();
  final hariIni = DateTime(acuan.year, acuan.month, acuan.day);
  final target = DateTime(date.year, date.month, date.day);
  final selisih = hariIni.difference(target).inDays;
  if (selisih == 0) return 'Hari ini';
  if (selisih == 1) return 'Kemarin';
  return formatTanggal(date);
}

/// Format aman untuk kolom teks tanggal; kembalikan `-` bila tidak valid.
String formatTanggalDariIso(String? iso) {
  final date = parseIsoDate(iso);
  return date == null ? '-' : formatTanggal(date);
}
