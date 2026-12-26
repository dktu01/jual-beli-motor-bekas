import 'package:flutter_test/flutter_test.dart';
import 'package:jual_beli_motor_bekas/logic/dealer_metrics.dart';
import 'package:jual_beli_motor_bekas/models/dealer_transaction.dart';
import 'package:jual_beli_motor_bekas/models/motor.dart';

Motor _motor(int id, int buyPrice, {String status = 'Tersedia'}) => Motor(
      id: id,
      brand: 'Honda',
      type: 'Unit $id',
      year: 2022,
      kilometers: 20000,
      condition: 'Baik',
      newPrice: 30000000,
      buyPrice: buyPrice,
      status: status,
    );

DealerTransaction _tx(
  int id,
  int motorId,
  String type,
  int amount,
  String date,
) =>
    DealerTransaction(
      id: id,
      motorId: motorId,
      type: type,
      amount: amount,
      date: date,
      note: '',
    );

/// Data uji dengan tanggal acuan 27 Desember 2026.
///
/// - Unit 1..4 berstatus Terjual, unit 5..6 masih Tersedia.
/// - Penjualan: Des 2026 (laba 2 jt), Okt 2026 (laba 5 jt), Jan 2026 (laba 4 jt),
///   Des 2025 (laba 6 jt), dan satu transaksi bertanggal rusak (laba 10 jt).
/// - Pembelian: Des 2026 (10 jt), Nov 2026 (20 jt), Jan 2026 (20 jt),
///   Des 2025 (20 jt).
List<Motor> _motors() => [
      _motor(1, 10000000, status: 'Terjual'),
      _motor(2, 20000000, status: 'Terjual'),
      _motor(3, 20000000, status: 'Terjual'),
      _motor(4, 20000000, status: 'Terjual'),
      _motor(5, 5000000),
      _motor(6, 7000000),
    ];

List<DealerTransaction> _transactions() => [
      _tx(101, 1, 'Jual', 12000000, '2026-12-05T09:00:00.000'),
      _tx(201, 1, 'Beli', 10000000, '2026-12-01T08:00:00.000'),
      _tx(202, 2, 'Beli', 20000000, '2026-11-20T08:00:00.000'),
      _tx(102, 2, 'Jual', 25000000, '2026-10-10T09:00:00.000'),
      _tx(103, 3, 'Jual', 24000000, '2026-01-15T09:00:00.000'),
      _tx(203, 3, 'Beli', 20000000, '2026-01-10T08:00:00.000'),
      _tx(104, 4, 'Jual', 26000000, '2025-12-31T23:00:00.000'),
      _tx(204, 4, 'Beli', 20000000, '2025-12-30T08:00:00.000'),
      _tx(105, 2, 'Jual', 30000000, 'bukan-tanggal'),
    ];

void main() {
  final now = DateTime(2026, 12, 27, 10);

  group('Metrik stok', () {
    test('nilai stok berjalan hanya menjumlahkan harga beli unit Tersedia', () {
      expect(stockValueOf(_motors()), 12000000);
    });

    test('countByStatus menghitung unit sesuai status', () {
      final motors = _motors();
      expect(countByStatus(motors, 'Tersedia'), 2);
      expect(countByStatus(motors, 'Terjual'), 4);
      expect(countByStatus(motors, 'Menunggu'), 0);
      expect(stockValueOf(const []), 0);
    });
  });

  group('Laba kotor & margin satu penjualan', () {
    test('laba kotor = harga jual − harga beli dealer', () {
      expect(saleProfit(salePrice: 16000000, buyPrice: 13500000), 2500000);
      expect(saleProfit(salePrice: 10000000, buyPrice: 12000000), -2000000);
    });

    test('margin = laba ÷ omzet × 100%, aman saat omzet nol', () {
      expect(marginPercent(2500000, 16000000), closeTo(15.625, 0.0001));
      expect(marginPercent(-1000000, 9000000), closeTo(-11.1111, 0.0001));
      expect(marginPercent(0, 0), 0.0);
      expect(marginPercent(500000, 0), 0.0);
    });
  });

  group('Laporan laba per periode', () {
    test('label periode sesuai tampilan', () {
      expect(ReportPeriod.bulanIni.label, 'Bulan ini');
      expect(ReportPeriod.tigaBulan.label, '3 bulan terakhir');
      expect(ReportPeriod.tahunIni.label, 'Tahun ini');
      expect(ReportPeriod.semua.label, 'Semua waktu');
    });

    test('Bulan ini hanya memuat transaksi Desember 2026', () {
      final report = buildProfitReport(
        motors: _motors(),
        transactions: _transactions(),
        period: ReportPeriod.bulanIni,
        now: now,
      );
      expect(report.sales.map((t) => t.id), [101]);
      expect(report.purchases.map((t) => t.id), [201]);
      expect(report.revenue, 12000000);
      expect(report.cost, 10000000);
      expect(report.profit, 2000000);
      expect(report.margin, closeTo(16.6667, 0.001));
      expect(report.purchaseTotal, 10000000);
      expect(report.profitOf(report.sales.first), 2000000);
      expect(report.motorOf(report.sales.first)?.buyPrice, 10000000);
    });

    test('3 bulan terakhir memuat Oktober–Desember 2026', () {
      final report = buildProfitReport(
        motors: _motors(),
        transactions: _transactions(),
        period: ReportPeriod.tigaBulan,
        now: now,
      );
      expect(report.sales.map((t) => t.id), [101, 102]);
      expect(report.purchases.map((t) => t.id), [201, 202]);
      expect(report.revenue, 37000000);
      expect(report.cost, 30000000);
      expect(report.profit, 7000000);
      expect(report.margin, closeTo(18.9189, 0.001));
      expect(report.purchaseTotal, 30000000);
    });

    test('Tahun ini memuat Januari–Desember 2026, tanpa transaksi 2025', () {
      final report = buildProfitReport(
        motors: _motors(),
        transactions: _transactions(),
        period: ReportPeriod.tahunIni,
        now: now,
      );
      expect(report.sales.map((t) => t.id), [101, 102, 103]);
      expect(report.purchases.map((t) => t.id), [201, 202, 203]);
      expect(report.revenue, 61000000);
      expect(report.cost, 50000000);
      expect(report.profit, 11000000);
      expect(report.margin, closeTo(18.0328, 0.001));
      expect(report.purchaseTotal, 50000000);
    });

    test('Semua waktu memuat seluruh transaksi termasuk tanggal rusak', () {
      final report = buildProfitReport(
        motors: _motors(),
        transactions: _transactions(),
        period: ReportPeriod.semua,
        now: now,
      );
      expect(report.sales.map((t) => t.id), [101, 102, 103, 104, 105]);
      expect(report.purchases.map((t) => t.id), [201, 202, 203, 204]);
      expect(report.revenue, 117000000);
      expect(report.cost, 90000000);
      expect(report.profit, 27000000);
      expect(report.margin, closeTo(23.0769, 0.001));
      expect(report.purchaseTotal, 70000000);
    });

    test('tren bulanan selalu 6 bulan (Jul–Des 2026) dari seluruh penjualan',
        () {
      for (final period in ReportPeriod.values) {
        final report = buildProfitReport(
          motors: _motors(),
          transactions: _transactions(),
          period: period,
          now: now,
        );
        expect(report.monthlyProfit, [0, 0, 0, 5000000, 0, 2000000],
            reason: '$period');
      }
    });

    test('batas awal periode inklusif dan batas akhir eksklusif', () {
      final motors = [_motor(1, 10000000, status: 'Terjual')];
      final report = buildProfitReport(
        motors: motors,
        transactions: [
          _tx(1, 1, 'Jual', 12000000, '2026-12-01T00:00:00.000'),
          _tx(2, 1, 'Jual', 12000000, '2027-01-01T00:00:00.000'),
        ],
        period: ReportPeriod.bulanIni,
        now: now,
      );
      expect(report.sales.map((t) => t.id), [1]);
      expect(report.revenue, 12000000);
    });

    test('data kosong menghasilkan nol dan margin 0 tanpa error', () {
      final report = buildProfitReport(
        motors: const [],
        transactions: const [],
        period: ReportPeriod.bulanIni,
        now: now,
      );
      expect(report.sales, isEmpty);
      expect(report.purchases, isEmpty);
      expect(report.revenue, 0);
      expect(report.cost, 0);
      expect(report.profit, 0);
      expect(report.margin, 0.0);
      expect(report.purchaseTotal, 0);
      expect(report.monthlyProfit, [0, 0, 0, 0, 0, 0]);
    });

    test('penjualan tanpa unit terkait memakai modal 0', () {
      final report = buildProfitReport(
        motors: const [],
        transactions: [_tx(1, 99, 'Jual', 15000000, '2026-12-02T09:00:00.000')],
        period: ReportPeriod.bulanIni,
        now: now,
      );
      expect(report.motorOf(report.sales.single), isNull);
      expect(report.profit, 15000000);
      expect(report.profitOf(report.sales.single), 15000000);
      expect(report.cost, 0);
    });
  });
}
