import '../models/dealer_transaction.dart';
import '../models/motor.dart';
import '../utils/formatters.dart';

/// Periode laporan laba.
enum ReportPeriod { bulanIni, tigaBulan, tahunIni, semua }

extension ReportPeriodX on ReportPeriod {
  String get label => switch (this) {
        ReportPeriod.bulanIni => 'Bulan ini',
        ReportPeriod.tigaBulan => '3 bulan terakhir',
        ReportPeriod.tahunIni => 'Tahun ini',
        ReportPeriod.semua => 'Semua waktu',
      };
}

/// Metrik read-only yang diturunkan dari data dealer.
///
/// Semua fungsi di sini murni (tanpa widget maupun database) sehingga aturan
/// ringkasan stok, laba kotor, margin, dan laporan periode dapat diuji lewat
/// unit test dan dipakai ulang oleh beberapa layar:
/// - [stockValueOf] & [countByStatus] → Dasbor
/// - [saleProfit] & [marginPercent] → Penjualan baru, Detail transaksi, Laporan
/// - [buildProfitReport] → Laporan laba
int stockValueOf(Iterable<Motor> motors) => motors
    .where((m) => m.status == 'Tersedia')
    .fold<int>(0, (sum, m) => sum + m.buyPrice);

int countByStatus(Iterable<Motor> motors, String status) =>
    motors.where((m) => m.status == status).length;

/// Laba kotor satu penjualan = harga jual − harga beli dealer unit.
int saleProfit({required int salePrice, required int buyPrice}) =>
    salePrice - buyPrice;

/// Margin laba dalam persen; `0` bila omzet nol.
double marginPercent(int profit, int revenue) =>
    revenue == 0 ? 0.0 : profit / revenue * 100;

/// Ringkasan laporan laba untuk satu [ReportPeriod] pada waktu [now].
///
/// Rumus mengikuti spesifikasi UAS:
/// - Laba kotor = omzet penjualan − modal (harga beli unit saat ini).
/// - Margin rata-rata = laba kotor ÷ omzet penjualan × 100%.
/// - Transaksi dengan tanggal tidak valid hanya masuk periode `semua`.
class ProfitReport {
  /// Transaksi penjualan pada periode terpilih (urutan dipertahankan).
  final List<DealerTransaction> sales;

  /// Transaksi pembelian pada periode terpilih (urutan dipertahankan).
  final List<DealerTransaction> purchases;

  final int revenue;
  final int cost;
  final int profit;
  final double margin;
  final int purchaseTotal;

  /// Laba kotor 6 bulan terakhir (bulan tertua → bulan berjalan).
  final List<int> monthlyProfit;

  final Map<int, Motor> _motorsById;

  const ProfitReport({
    required this.sales,
    required this.purchases,
    required this.revenue,
    required this.cost,
    required this.profit,
    required this.margin,
    required this.purchaseTotal,
    required this.monthlyProfit,
    required Map<int, Motor> motorsById,
  }) : _motorsById = motorsById;

  Motor? motorOf(DealerTransaction transaction) =>
      _motorsById[transaction.motorId];

  /// Laba kotor satu transaksi penjualan; modal `0` bila unit sudah dihapus.
  int profitOf(DealerTransaction sale) => saleProfit(
        salePrice: sale.amount,
        buyPrice: motorOf(sale)?.buyPrice ?? 0,
      );
}

/// Menyusun [ProfitReport] dari data stok & transaksi untuk [period].
///
/// Fungsi ini tidak mengubah data apa pun (read-only).
ProfitReport buildProfitReport({
  required List<Motor> motors,
  required List<DealerTransaction> transactions,
  required ReportPeriod period,
  required DateTime now,
}) {
  final motorsById = <int, Motor>{
    for (final m in motors)
      if (m.id != null) m.id!: m,
  };

  Motor? motorOf(DealerTransaction t) => motorsById[t.motorId];
  int profitOf(DealerTransaction t) => saleProfit(
        salePrice: t.amount,
        buyPrice: motorOf(t)?.buyPrice ?? 0,
      );

  DateTime? start;
  DateTime? endExclusive;
  switch (period) {
    case ReportPeriod.bulanIni:
      start = DateTime(now.year, now.month, 1);
      endExclusive = DateTime(now.year, now.month + 1, 1);
    case ReportPeriod.tigaBulan:
      start = DateTime(now.year, now.month - 2, 1);
      endExclusive = DateTime(now.year, now.month + 1, 1);
    case ReportPeriod.tahunIni:
      start = DateTime(now.year, 1, 1);
      endExclusive = DateTime(now.year + 1, 1, 1);
    case ReportPeriod.semua:
      start = null;
      endExclusive = null;
  }

  bool inPeriod(DealerTransaction t) {
    final date = parseIsoDate(t.date);
    if (date == null) return period == ReportPeriod.semua;
    if (start != null && date.isBefore(start)) return false;
    if (endExclusive != null && !date.isBefore(endExclusive)) return false;
    return true;
  }

  final allSales = transactions.where((t) => t.type == 'Jual').toList();
  final sales = allSales.where(inPeriod).toList();
  final purchases =
      transactions.where((t) => t.type == 'Beli' && inPeriod(t)).toList();

  final revenue = sales.fold<int>(0, (sum, t) => sum + t.amount);
  final cost =
      sales.fold<int>(0, (sum, t) => sum + (motorOf(t)?.buyPrice ?? 0));
  final profit = revenue - cost;
  final purchaseTotal = purchases.fold<int>(0, (sum, t) => sum + t.amount);

  // Grafik 6 bulan terakhir (termasuk bulan berjalan) dari seluruh transaksi
  // penjualan, terlepas dari periode laporan yang sedang dipilih.
  final monthlyProfit = <int>[];
  for (var i = 5; i >= 0; i--) {
    final monthStart = DateTime(now.year, now.month - i, 1);
    final monthEnd = DateTime(now.year, now.month - i + 1, 1);
    var monthProfit = 0;
    for (final t in allSales) {
      final date = parseIsoDate(t.date);
      if (date == null) continue;
      if (date.isBefore(monthStart) || !date.isBefore(monthEnd)) continue;
      monthProfit += profitOf(t);
    }
    monthlyProfit.add(monthProfit);
  }

  return ProfitReport(
    sales: sales,
    purchases: purchases,
    revenue: revenue,
    cost: cost,
    profit: profit,
    margin: marginPercent(profit, revenue),
    purchaseTotal: purchaseTotal,
    monthlyProfit: monthlyProfit,
    motorsById: motorsById,
  );
}
