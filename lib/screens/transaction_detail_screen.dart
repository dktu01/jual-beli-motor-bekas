import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../app/app_routes.dart';
import '../logic/dealer_metrics.dart';
import '../logic/valuation.dart';
import '../providers/auth_provider.dart';
import '../providers/dealer_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../utils/formatters.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_card.dart';
import '../widgets/info_row.dart';
import '../widgets/money_text.dart';
import '../widgets/motor_card.dart';
import '../widgets/responsive.dart';
import '../widgets/section_header.dart';
import '../widgets/state_views.dart';
import '../widgets/status_badge.dart';

/// Detail satu transaksi: informasi transaksi, ringkasan laba (untuk
/// penjualan), atau ringkasan pembelian (untuk stok masuk).
class TransactionDetailScreen extends StatelessWidget {
  final int transactionId;

  const TransactionDetailScreen({super.key, required this.transactionId});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<DealerProvider>();
    final account = context.watch<AuthProvider>().account;
    final theme = Theme.of(context);
    final tx = p.transactions.where((t) => t.id == transactionId).firstOrNull;

    if (tx == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail transaksi')),
        body: EmptyState(
          icon: Icons.receipt_long_outlined,
          title: 'Transaksi tidak ditemukan',
          message: 'Transaksi mungkin sudah terhapus bersama unitnya.',
          actionLabel: 'Kembali',
          onAction: () => Navigator.of(context).maybePop(),
        ),
      );
    }

    final motor = p.motors.where((m) => m.id == tx.motorId).firstOrNull;
    final isSale = tx.type == 'Jual';
    final date = parseIsoDate(tx.date);
    final note = tx.note.trim();

    final hero = AppCard(
      highlight: true,
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppOverline('DETAIL TRANSAKSI'),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              StatusBadge(
                label: isSale ? 'Penjualan' : 'Pembelian',
                tone: isSale ? BadgeTone.success : BadgeTone.info,
              ),
              if (date != null) ...[
                const SizedBox(width: AppSpacing.sm),
                StatusBadge(
                    label: formatTanggal(date),
                    tone: BadgeTone.neutral,
                    dot: false),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              rupiah(tx.amount),
              style: const TextStyle(
                fontFamily: AppTypography.display,
                fontSize: 42,
                fontWeight: FontWeight.w700,
                height: 1.05,
                color: AppColors.textPrimary,
                fontFeatures: AppTypography.tabularFigures,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            isSale
                ? 'Total nilai penjualan unit'
                : 'Total nilai pembelian unit (harga beli dealer)',
            style: theme.textTheme.bodySmall
                ?.copyWith(color: AppColors.textSecondary),
          ),
        ],
      ),
    );

    final info = AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppOverline('INFORMASI TRANSAKSI', color: AppColors.textMuted),
          const SizedBox(height: AppSpacing.sm),
          InfoRow(
            label: 'Jenis transaksi',
            value: isSale ? 'Penjualan unit' : 'Pembelian unit (stok masuk)',
          ),
          InfoRow(
            label: 'Unit motor',
            value: motor == null
                ? 'Unit tidak ditemukan'
                : '${motorDisplayName(motor)} · ${motor.year}',
          ),
          InfoRow(
            label: 'Tanggal',
            value: date == null ? '-' : formatTanggalJam(date),
          ),
          InfoRow(
            label: isSale ? 'Penjual (petugas)' : 'Petugas pencatat',
            value: account == null ? '-' : account.namaLengkap,
          ),
          InfoRow(label: 'Dealer', value: account?.namaDealer ?? '-'),
          if (isSale)
            InfoRow(
              label: 'Nama pembeli (catatan)',
              value: note.isEmpty ? 'Tidak dicatat' : note,
            )
          else
            InfoRow(label: 'Catatan', value: note.isEmpty ? '-' : note),
          InfoRow(
            label: 'Status unit saat ini',
            value: motor?.status ?? '-',
            valueColor: motor?.status == 'Tersedia'
                ? AppColors.success
                : AppColors.textSecondary,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Petugas mengikuti akun dealer yang sedang masuk. Nama pembeli disimpan pada catatan transaksi.',
            style: theme.textTheme.bodySmall
                ?.copyWith(color: AppColors.textMuted, height: 1.4),
          ),
        ],
      ),
    );

    final Widget summary;
    if (motor == null) {
      summary = const InfoBanner(
        message:
            'Unit terkait transaksi ini sudah tidak ada di stok, sehingga ringkasan modal dan laba tidak dapat ditampilkan.',
        tone: BannerTone.warning,
      );
    } else if (isSale) {
      final profit = saleProfit(salePrice: tx.amount, buyPrice: motor.buyPrice);
      final margin = marginPercent(profit, tx.amount);
      summary = AppCard(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AppOverline('RINGKASAN LABA', color: AppColors.textMuted),
            const SizedBox(height: AppSpacing.sm),
            InfoRow(
                label: 'Modal unit (harga beli dealer)',
                value: rupiah(motor.buyPrice)),
            InfoRow(label: 'Harga jual', value: rupiah(tx.amount)),
            const Divider(height: 18),
            InfoRow(
              label: 'Laba kotor',
              value: rupiah(profit),
              valueColor: profit >= 0 ? AppColors.success : AppColors.error,
              bold: true,
            ),
            InfoRow(
                label: 'Margin laba', value: formatPersen(margin), bold: true),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Modal memakai harga beli unit saat ini. Mengubah harga beli unit di Detail Unit akan memengaruhi ringkasan ini dan laporan secara retroaktif.',
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: AppColors.textMuted, height: 1.4),
            ),
          ],
        ),
      );
    } else {
      summary = AppCard(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AppOverline('RINGKASAN PEMBELIAN',
                color: AppColors.textMuted),
            const SizedBox(height: AppSpacing.sm),
            InfoRow(
                label: 'Harga beli tercatat',
                value: rupiah(tx.amount),
                bold: true),
            InfoRow(label: 'Harga baru', value: rupiah(motor.newPrice)),
            InfoRow(
              label: 'Target harga jual',
              value: motor.targetPrice != null
                  ? rupiah(motor.targetPrice!)
                  : 'Belum ditetapkan',
              valueColor: motor.targetPrice != null
                  ? AppColors.primary
                  : AppColors.textSecondary,
              bold: motor.targetPrice != null,
            ),
            InfoRow(
              label: 'Harga jual minimum (110%)',
              value: rupiah(Valuation.minimumSalePrice(motor.buyPrice)),
              valueColor: AppColors.success,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Pembelian unit baru otomatis mencatat transaksi stok masuk sebesar harga beli dealer.',
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: AppColors.textMuted, height: 1.4),
            ),
          ],
        ),
      );
    }

    final viewUnit = motor?.id == null
        ? null
        : SecondaryButton(
            label: 'Lihat detail unit',
            icon: Icons.two_wheeler_outlined,
            onPressed: () => AppRoutes.motorDetail(context, motor!.id!),
          );

    return Scaffold(
      appBar: AppBar(title: const Text('Detail transaksi')),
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
              maxWidth: 960,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth < 800) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        hero,
                        const SizedBox(height: AppSpacing.lg),
                        info,
                        const SizedBox(height: AppSpacing.lg),
                        const SectionHeader(title: 'Ringkasan nilai'),
                        const SizedBox(height: AppSpacing.sm),
                        summary,
                        if (viewUnit != null) ...[
                          const SizedBox(height: AppSpacing.lg),
                          viewUnit,
                        ],
                      ],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 6,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            hero,
                            const SizedBox(height: AppSpacing.lg),
                            info
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xxl),
                      Expanded(
                        flex: 5,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const SectionHeader(title: 'Ringkasan nilai'),
                            const SizedBox(height: AppSpacing.sm),
                            summary,
                            if (viewUnit != null) ...[
                              const SizedBox(height: AppSpacing.lg),
                              viewUnit,
                            ],
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
