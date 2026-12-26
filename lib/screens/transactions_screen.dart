import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../app/app_routes.dart';
import '../models/dealer_transaction.dart';
import '../providers/dealer_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../utils/formatters.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_card.dart';
import '../widgets/app_dialogs.dart';
import '../widgets/filter_chip_bar.dart';
import '../widgets/money_text.dart';
import '../widgets/responsive.dart';
import '../widgets/search_field.dart';
import '../widgets/section_header.dart';
import '../widgets/stat_card.dart';
import '../widgets/state_views.dart';
import '../widgets/transaction_tile.dart';

/// Tab Transaksi: riwayat pembelian & penjualan yang dikelompokkan per bulan.
///
/// Tombol "Jual motor" membuka form penjualan terpisah (`SaleScreen`).
class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  final _search = TextEditingController();
  TransactionFilter _filter = TransactionFilter.semua;
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool _matchesFilter(DealerTransaction t) => switch (_filter) {
        TransactionFilter.semua => true,
        TransactionFilter.pembelian => t.type == 'Beli',
        TransactionFilter.penjualan => t.type == 'Jual',
      };

  Future<void> _openFilterDialog() async {
    final result = await showTransactionFilterDialog(context, _filter);
    if (result != null && mounted) setState(() => _filter = result);
  }

  void _reset() {
    _search.clear();
    setState(() {
      _query = '';
      _filter = TransactionFilter.semua;
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<DealerProvider>();
    final padding = context.pagePadding;
    final theme = Theme.of(context);

    if (p.loading && p.motors.isEmpty && p.transactions.isEmpty) {
      return const LoadingState(label: 'Memuat transaksi...');
    }
    if (p.error != null && p.motors.isEmpty && p.transactions.isEmpty && !p.loading) {
      return ErrorState(message: p.error!, onRetry: () => p.initialize());
    }

    final all = p.transactions;
    final sales = all.where((t) => t.type == 'Jual').toList();
    final purchases = all.where((t) => t.type == 'Beli').toList();
    final salesTotal = sales.fold<int>(0, (sum, t) => sum + t.amount);
    final purchaseTotal = purchases.fold<int>(0, (sum, t) => sum + t.amount);

    final query = _query.trim().toLowerCase();
    final filtered = all.where((t) {
      if (!_matchesFilter(t)) return false;
      if (query.isEmpty) return true;
      final motor = p.motors.where((m) => m.id == t.motorId).firstOrNull;
      final unitName = motor == null ? '' : '${motor.brand} ${motor.type}';
      final jenis = t.type == 'Jual' ? 'penjualan' : 'pembelian';
      final haystack = '$unitName $jenis ${t.note} ${t.amount} ${rupiah(t.amount)}'.toLowerCase();
      return haystack.contains(query);
    }).toList();

    // Kelompokkan per bulan (data sudah terurut terbaru lebih dulu dari DB).
    final grouped = <String, List<DealerTransaction>>{};
    final labels = <String, String>{};
    for (final t in filtered) {
      final date = parseIsoDate(t.date);
      final key = date == null ? 'tanpa-tanggal' : '${date.year}-${date.month.toString().padLeft(2, '0')}';
      labels[key] = date == null ? 'Tanpa tanggal' : formatBulanTahun(date);
      grouped.putIfAbsent(key, () => []).add(t);
    }

    final hasActiveFilter = _filter != TransactionFilter.semua || query.isNotEmpty;

    return RefreshIndicator(
      onRefresh: () => context.read<DealerProvider>().refresh(),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(padding, AppSpacing.lg, padding, AppSpacing.xxxl),
        children: [
          ContentConstraint(
            maxWidth: 1000,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const AppOverline('RIWAYAT'),
                          const SizedBox(height: 4),
                          Text('Transaksi', style: theme.textTheme.headlineMedium),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    PrimaryButton(
                      label: 'Jual motor',
                      icon: Icons.sell_outlined,
                      expanded: false,
                      onPressed: () => AppRoutes.sale(context),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                if (p.error != null) ...[
                  InfoBanner(message: 'Gagal memuat ulang transaksi: ${p.error}', tone: BannerTone.warning),
                  const SizedBox(height: AppSpacing.md),
                ],
                Row(
                  children: [
                    Expanded(
                      child: StatCard(
                        label: 'Total penjualan · ${sales.length} trx',
                        value: rupiahCompact(salesTotal),
                        icon: Icons.sell_outlined,
                        accent: AppColors.success,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: StatCard(
                        label: 'Total pembelian · ${purchases.length} trx',
                        value: rupiahCompact(purchaseTotal),
                        icon: Icons.shopping_cart_outlined,
                        accent: AppColors.info,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: StatCard(
                        label: 'Laba terealisasi',
                        value: rupiahCompact(p.totalProfit),
                        icon: Icons.trending_up,
                        accent: AppColors.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  children: [
                    Expanded(
                      child: AppSearchField(
                        controller: _search,
                        hint: 'Cari unit, pembeli, atau catatan',
                        onChanged: (value) => setState(() => _query = value),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    AppIconButton(
                      icon: Icons.tune,
                      tooltip: 'Filter transaksi',
                      size: 50,
                      color: hasActiveFilter ? AppColors.primary : AppColors.textSecondary,
                      onPressed: _openFilterDialog,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                AppFilterChipBar(
                  items: [
                    for (final filter in TransactionFilter.values)
                      AppFilterChipItem(
                        label: filter.chipLabel,
                        count: switch (filter) {
                          TransactionFilter.semua => '${all.length}',
                          TransactionFilter.pembelian => '${purchases.length}',
                          TransactionFilter.penjualan => '${sales.length}',
                        },
                        selected: _filter == filter,
                        onTap: () => setState(() => _filter = filter),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                if (all.isEmpty)
                  AppCard(
                    color: AppColors.surfaceLow,
                    child: EmptyState(
                      icon: Icons.receipt_long_outlined,
                      title: 'Belum ada transaksi',
                      message: 'Transaksi pembelian tercatat otomatis saat unit baru disimpan. Catat penjualan lewat tombol Jual motor.',
                      actionLabel: 'Jual motor',
                      onAction: () => AppRoutes.sale(context),
                    ),
                  )
                else if (filtered.isEmpty)
                  AppCard(
                    color: AppColors.surfaceLow,
                    child: EmptyState(
                      icon: Icons.search_off,
                      title: 'Tidak ada transaksi yang cocok',
                      message: 'Coba kata kunci lain atau ubah filter jenis transaksi.',
                      actionLabel: 'Reset filter',
                      onAction: _reset,
                    ),
                  )
                else
                  for (final entry in grouped.entries) ...[
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm, top: 4),
                      child: SectionHeader(
                        title: labels[entry.key] ?? 'Tanpa tanggal',
                        trailing: Text(
                          '${entry.value.length} transaksi',
                          style: theme.textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
                        ),
                      ),
                    ),
                    for (final t in entry.value) ...[
                      Builder(
                        builder: (context) {
                          final motor = p.motors.where((m) => m.id == t.motorId).firstOrNull;
                          return TransactionTile(
                            transaction: t,
                            motor: motor,
                            onTap: t.id == null
                                ? null
                                : () => AppRoutes.transactionDetail(context, t.id!),
                          );
                        },
                      ),
                      const SizedBox(height: AppSpacing.sm),
                    ],
                    const SizedBox(height: AppSpacing.sm),
                  ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
