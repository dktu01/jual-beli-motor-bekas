import 'package:flutter_test/flutter_test.dart';
import 'package:jual_beli_motor_bekas/utils/formatters.dart';
import 'package:jual_beli_motor_bekas/utils/validators.dart';
import 'package:jual_beli_motor_bekas/widgets/money_text.dart';

void main() {
  group('format rupiah', () {
    test('rupiah penuh memakai pemisah ribuan', () {
      expect(rupiah(18000000), 'Rp18.000.000');
      expect(rupiah(0), 'Rp0');
    });

    test('rupiahCompact meringkas jutaan, ribuan, miliaran', () {
      expect(rupiahCompact(18400000), 'Rp18,4 jt');
      expect(rupiahCompact(20000000), 'Rp20 jt');
      expect(rupiahCompact(950000), 'Rp950 rb');
      expect(rupiahCompact(2000000000), 'Rp2 M');
      expect(rupiahCompact(750), 'Rp750');
      expect(rupiahCompact(-2500000), '-Rp2,5 jt');
    });

    test('formatPersen memakai koma desimal', () {
      expect(formatPersen(24.5), '24,5%');
      expect(formatPersen(0), '0%');
      expect(formatPersen(110.0), '110%');
    });

    test('formatAngka memakai pemisah ribuan', () {
      expect(formatAngka(25000), '25.000');
    });
  });

  group('format tanggal', () {
    test('tanggal Indonesia tanpa inisialisasi locale', () {
      final date = DateTime(2026, 12, 24, 14, 5);
      expect(formatTanggal(date), '24 Des 2026');
      expect(formatTanggalLengkap(date), 'Kamis, 24 Des 2026');
      expect(formatJam(date), '14:05');
      expect(formatTanggalJam(date), 'Kamis, 24 Des 2026 · 14:05');
      expect(formatBulanTahun(date), 'Desember 2026');
      expect(formatBulanSingkat(date), 'Des');
    });

    test('tanggal relatif', () {
      final now = DateTime(2026, 12, 24, 9);
      expect(formatTanggalRelatif(DateTime(2026, 12, 24, 1), now: now), 'Hari ini');
      expect(formatTanggalRelatif(DateTime(2026, 12, 23, 23), now: now), 'Kemarin');
      expect(formatTanggalRelatif(DateTime(2026, 12, 20), now: now), '20 Des 2026');
    });

    test('parse aman untuk data tidak valid', () {
      expect(parseIsoDate('bukan-tanggal'), isNull);
      expect(parseIsoDate(''), isNull);
      expect(parseIsoDate(null), isNull);
      expect(formatTanggalDariIso('rusak'), '-');
      expect(formatTanggalDariIso('2026-12-24T14:05:00.000'), '24 Des 2026');
    });
  });

  group('validator', () {
    test('email', () {
      expect(Validators.email('admin@dealer.id'), isNull);
      expect(Validators.email(''), 'Email kerja wajib diisi.');
      expect(Validators.email('bukan-email'), 'Format email belum benar. Contoh: admin@dealer.id');
    });

    test('kata sandi & konfirmasi', () {
      expect(Validators.password('12345678'), isNull);
      expect(Validators.password('1234567'), 'Kata sandi minimal 8 karakter.');
      expect(Validators.confirmPassword('rahasia1', 'rahasia1'), isNull);
      expect(Validators.confirmPassword('rahasia2', 'rahasia1'), 'Konfirmasi kata sandi belum sama.');
    });

    test('angka bulat non-negatif', () {
      expect(Validators.nonNegativeInt('0', 'Kilometer'), isNull);
      expect(Validators.nonNegativeInt('25000', 'Kilometer'), isNull);
      expect(Validators.nonNegativeInt('-5', 'Kilometer'), isNotNull);
      expect(Validators.nonNegativeInt('abc', 'Kilometer'), isNotNull);
    });
  });
}
