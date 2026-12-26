import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../app/app_routes.dart';
import '../logic/dealer_metrics.dart';
import '../models/dealer_transaction.dart';
import '../models/motor.dart';
import '../providers/dealer_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../utils/formatters.dart';
import '../widgets/app_card.dart';
import '../widgets/app_text_field.dart';
import '../widgets/bar_chart.dart';
import '../widgets/info_row.dart';
import '../widgets/money_text.dart';
import '../widgets/motor_card.dart';
import '../widgets/responsive.dart';
import '../widgets/section_header.dart';
import '../widgets/stat_card.dart';
import '../widgets/state_views.dart';

/// Laporan laba: hero laba kotor sesuai periode, KPI, grafik batang laba
/// bulanan (6 bulan terakhir), dan rincian transaksi penjualan pada periode.
///
/// Seluruh angka diturunkan read-only lewat [buildProfitReport] di
/// `lib/logic/dealer_metrics.dart` — tidak ada data yang diubah dan tidak ada
/// rumus bisnis yang ditulis di layar.
class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  ReportPeriod _period = ReportPeriod.bulanIni;

  @override
  Widget build(BuildContext context) {
    final p = context.watch<DealerProvider>();
    if (p.loading && p.motors.isEmpty && p.transactions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Laporan laba')),
        body: const LoadingState(label: 'Memuat laporan...'),
      );
    }
    if (p.error != null &&
        p.motors.isEmpty &&
        p.transactions.isEmpty &&
        !p.loading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Laporan laba')),
        body: ErrorState(message: p.error!, onRetry: () => p.initialize()),
      );
    }

    final theme = Theme.of(context);
    final now = DateTime.now();
    final report = buildProfitReport(
      motors: p.motors,
      transactions: p.transactions,
      period: _period,
      now: now,
    );
    final sales = report.sales;
    final revenue = report.revenue;
    final cost = report.cost;
    final profit = report.profit;
    final margin = report.margin;
    final purchaseTotal = report.purchaseTotal;
    Motor? motorOf(DealerTransaction t) => report.motorOf(t);
    int profitOf(DealerTransaction t) => report.profitOf(t);

    // Grafik 6 bulan terakhir (bulan tertua → bulan berjalan).
    final points = <BarChartPoint>[
      for (var i = 0; i < report.monthlyProfit.length; i++)
        BarChartPoint(
          label: formatBulanSingkat(
            DateTime(
              now.year,
              now.month - (report.monthlyProfit.length - 1 - i),
              1,
            ),
          ),
          value: report.monthlyProfit[i],
          highlight: i == report.monthlyProfit.length - 1,
        ),
    ];

    final hero = AppCard(
      highlight: true,
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppOverline('LABA KOTOR · ${_period.label.toUpperCase()}'),
          const SizedBox(height: AppSpacing.md),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              rupiahCompact(profit),
              style: const TextStyle(
                fontFamily: AppTypography.display,
                fontSize: 44,
                fontWeight: FontWeight.w700,
                height: 1.02,
                color: AppColors.textPrimary,
                fontFeatures: AppTypography.tabularFigures,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            rupiah(profit),
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
              fontFeatures: AppTypography.tabularFigures,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              _ReportPill(label: 'Omzet ${rupiahCompact(revenue)}'),
              _ReportPill(label: 'Modal ${rupiahCompact(cost)}'),
              _ReportPill(label: 'Margin ${formatPersen(margin)}'),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Laba kotor = omzet penjualan − modal (harga beli unit saat ini).',
            style: theme.textTheme.bodySmall
                ?.copyWith(color: AppColors.textMuted, fontSize: 11.5),
          ),
        ],
      ),
    );

    final kpi = Row(
      children: [
        Expanded(
          child: StatCard(
            label: 'Unit terjual',
            value: '${sales.length}',
            icon: Icons.sell_outlined,
            accent: AppColors.success,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: StatCard(
            label: 'Transaksi pembelian',
            value: '${report.purchases.length}',
            icon: Icons.shopping_cart_outlined,
            accent: AppColors.info,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: StatCard(
            label: 'Margin rata-rata',
            value: formatPersen(margin),
            icon: Icons.percent,
            accent: AppColors.primary,
          ),
        ),
      ],
    );

    final chart = AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            title: 'Tren laba bulanan',
            subtitle: '6 bulan terakhir · seluruh transaksi penjualan',
          ),
          const SizedBox(height: AppSpacing.lg),
          MiniBarChart(points: points, height: 160),
          const SizedBox(height: AppSpacing.sm),
          const ChartLegend(),
        ],
      ),
    );

    final detail = AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppOverline('RINCIAN PERIODE', color: AppColors.textMuted),
          const SizedBox(height: 4),
          Text('Penjualan pada periode', style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          if (sales.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceHigh,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: const Icon(Icons.receipt_long_outlined,
                        size: 18, color: AppColors.textMuted),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      'Belum ada transaksi penjualan pada periode ${_period.label.toLowerCase()}.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            for (var i = 0; i < sales.length; i++) ...[
              if (i > 0) const Divider(height: 1),
              _SaleSummaryRow(
                transaction: sales[i],
                motor: motorOf(sales[i]),
                profit: profitOf(sales[i]),
                onTap: sales[i].id == null
                    ? null
                    : () => AppRoutes.transactionDetail(context, sales[i].id!),
              ),
            ],
          const Divider(height: 24),
          InfoRow(label: 'Omzet penjualan', value: rupiah(revenue)),
          InfoRow(label: 'Modal motor terjual', value: rupiah(cost)),
          InfoRow(
            label: 'Laba kotor',
            value: rupiah(profit),
            valueColor: profit >= 0 ? AppColors.primary : AppColors.error,
            bold: true,
          ),
          InfoRow(
              label: 'Margin rata-rata',
              value: formatPersen(margin),
              bold: true),
          const Divider(height: 20),
          InfoRow(
              label: 'Jumlah penjualan', value: '${sales.length} transaksi'),
          InfoRow(
              label: 'Jumlah pembelian',
              value: '${report.purchases.length} transaksi'),
          InfoRow(label: 'Total nilai pembelian', value: rupiah(purchaseTotal)),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Ringkasan memakai harga beli unit saat ini. Mengubah harga beli unit akan memengaruhi laporan secara retroaktif.',
            style: theme.textTheme.bodySmall
                ?.copyWith(color: AppColors.textMuted, height: 1.4),
          ),
        ],
      ),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Laporan laba')),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            context.pagePadding,
            AppSpacing.md,
            context.pagePadding,
            AppSpacing.xxxl,
          ),
          children: [
            ContentConstraint(
              maxWidth: 1100,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AppOverline('LAPORAN'),
                  const SizedBox(height: AppSpacing.sm),
                  Text('Laporan laba dealer',
                      style: theme.textTheme.headlineMedium),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Pantau omzet, modal, dan laba kotor penjualan unit sesuai periode yang dipilih.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 300),
                    child: AppDropdownField<ReportPeriod>(
                      label: 'Periode laporan',
                      value: _period,
                      items: [
                        for (final period in ReportPeriod.values)
                          DropdownMenuItem(
                              value: period, child: Text(period.label)),
                      ],
                      onChanged: (value) {
                        if (value != null) setState(() => _period = value);
                      },
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final left = Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          hero,
                          const SizedBox(height: AppSpacing.md),
                          kpi,
                          const SizedBox(height: AppSpacing.lg),
                          chart
                        ],
                      );
                      if (constraints.maxWidth < 860) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            left,
                            const SizedBox(height: AppSpacing.lg),
                            detail
                          ],
                        );
                      }
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 6, child: left),
                          const SizedBox(width: AppSpacing.xxl),
                          Expanded(flex: 5, child: detail),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReportPill extends StatelessWidget {
  final String label;
  const _ReportPill({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.background.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.outlineStrong),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontFamily: AppTypography.body,
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
          fontFeatures: AppTypography.tabularFigures,
        ),
      ),
    );
  }
}

class _SaleSummaryRow extends StatelessWidget {
  final DealerTransaction transaction;
  final Motor? motor;
  final int profit;
  final VoidCallback? onTap;

  const _SaleSummaryRow({
    required this.transaction,
    required this.motor,
    required this.profit,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final date = parseIsoDate(transaction.date);
    final note = transaction.note.trim();
    final name =
        motor == null ? 'Unit tidak ditemukan' : motorDisplayName(motor!);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: theme.textTheme.titleSmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${date == null ? '-' : formatTanggal(date)}${note.isEmpty ? '' : ' · Pembeli: $note'}',
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: AppColors.textMuted),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  rupiah(transaction.amount),
                  style: const TextStyle(
                    fontFamily: AppTypography.body,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                    fontFeatures: AppTypography.tabularFigures,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Laba ${rupiah(profit)}',
                  style: TextStyle(
                    fontFamily: AppTypography.body,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: profit >= 0 ? AppColors.success : AppColors.error,
                    fontFeatures: AppTypography.tabularFigures,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
