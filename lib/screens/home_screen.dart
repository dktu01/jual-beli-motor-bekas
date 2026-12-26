import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../app/app_routes.dart';
import '../logic/dealer_metrics.dart';
import '../models/dealer_transaction.dart';
import '../providers/auth_provider.dart';
import '../providers/dealer_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_card.dart';
import '../widgets/money_text.dart';
import '../widgets/responsive.dart';
import '../widgets/section_header.dart';
import '../widgets/stat_card.dart';
import '../widgets/state_views.dart';
import '../widgets/transaction_tile.dart';
import 'motor_list_screen.dart';
import 'transactions_screen.dart';

/// Tab Dasbor: ringkasan nilai stok, KPI, aksi cepat, dan aktivitas terbaru.
///
/// Seluruh angka diturunkan read-only dari data [DealerProvider]:
/// - Nilai stok berjalan = Σ `buyPrice` unit berstatus `Tersedia`.
/// - Laba terealisasi = [DealerProvider.totalProfit].
class HomeScreen extends StatelessWidget {
  final ValueChanged<int>? onNavigate;

  const HomeScreen({super.key, this.onNavigate});

  void _openTab(BuildContext context, int index) {
    final navigate = onNavigate;
    if (navigate != null) {
      navigate(index);
      return;
    }
    final Widget? page = switch (index) {
      1 => const _EmbeddedTab(title: 'Stok', child: MotorListScreen()),
      2 => const _EmbeddedTab(title: 'Transaksi', child: TransactionsScreen()),
      _ => null,
    };
    if (page != null) AppRoutes.push<void>(context, page);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<DealerProvider>();
    final auth = context.watch<AuthProvider>();
    final account = auth.account;
    final padding = context.pagePadding;

    if (p.loading && p.motors.isEmpty && p.transactions.isEmpty) {
      return const LoadingState(label: 'Memuat data dealer...');
    }
    if (p.error != null && p.motors.isEmpty && p.transactions.isEmpty) {
      return ErrorState(message: p.error!, onRetry: () => p.initialize());
    }

    final stockValue = stockValueOf(p.motors);
    final soldCount = countByStatus(p.motors, 'Terjual');
    final recent = p.transactions.take(4).toList();
    final hour = DateTime.now().hour;
    final greeting = hour < 11
        ? 'Selamat pagi'
        : hour < 15
            ? 'Selamat siang'
            : hour < 18
                ? 'Selamat sore'
                : 'Selamat malam';
    final namaAdmin = (account?.namaLengkap.trim().isNotEmpty ?? false)
        ? account!.namaLengkap.trim().split(RegExp(r'\s+')).first
        : 'Dealer';

    return RefreshIndicator(
      onRefresh: () => context.read<DealerProvider>().refresh(),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
            padding, AppSpacing.lg, padding, AppSpacing.xxxl),
        children: [
          ContentConstraint(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (p.error != null) ...[
                  InfoBanner(
                    message: 'Gagal memuat ulang data: ${p.error}',
                    tone: BannerTone.warning,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const AppOverline('RINGKASAN HARI INI'),
                          const SizedBox(height: 4),
                          Text(
                            '$greeting, $namaAdmin',
                            style: Theme.of(context).textTheme.headlineSmall,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Tooltip(
                      message: 'Profil admin',
                      child: InkWell(
                        borderRadius: BorderRadius.circular(24),
                        onTap: () => AppRoutes.profile(context),
                        child: Container(
                          width: 42,
                          height: 42,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: AppColors.primaryContainer,
                            shape: BoxShape.circle,
                            border: Border.all(
                                color:
                                    AppColors.primary.withValues(alpha: 0.45)),
                          ),
                          child: Text(
                            account?.inisial ?? 'D',
                            style: const TextStyle(
                              fontFamily: AppTypography.body,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.onPrimaryContainer,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final twoColumn = constraints.maxWidth >= 860;
                    final left = Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _StockHeroCard(
                            stockValue: stockValue,
                            stockCount: p.stockCount,
                            totalUnits: p.motors.length),
                        const SizedBox(height: AppSpacing.md),
                        _KpiRow(
                          stockCount: p.stockCount,
                          soldCount: soldCount,
                          totalProfit: p.totalProfit,
                        ),
                        const SizedBox(height: AppSpacing.xxl),
                        const SectionHeader(
                          title: 'Aksi cepat',
                          subtitle:
                              'Catat pembelian, penjualan, atau hitung estimasi harga.',
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Row(
                          children: [
                            Expanded(
                              child: _QuickAction(
                                label: 'Pembelian',
                                icon: Icons.add_shopping_cart,
                                accent: AppColors.primary,
                                onTap: () => AppRoutes.purchase(context),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: _QuickAction(
                                label: 'Penjualan',
                                icon: Icons.point_of_sale,
                                accent: AppColors.success,
                                onTap: () => AppRoutes.sale(context),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: _QuickAction(
                                label: 'Estimasi',
                                icon: Icons.calculate_outlined,
                                accent: AppColors.info,
                                onTap: () => AppRoutes.estimation(context),
                              ),
                            ),
                          ],
                        ),
                      ],
                    );

                    final right = Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SectionHeader(
                          title: 'Aktivitas terbaru',
                          subtitle: p.transactions.isEmpty
                              ? 'Belum ada transaksi tercatat'
                              : '${p.transactions.length} transaksi tercatat',
                          trailing: AppTextButton(
                            label: 'Lihat semua',
                            onPressed: () => _openTab(context, 2),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        if (recent.isEmpty)
                          AppCard(
                            color: AppColors.surfaceLow,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryContainer,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(Icons.receipt_long_outlined,
                                      size: 20, color: AppColors.primary),
                                ),
                                const SizedBox(height: AppSpacing.md),
                                Text(
                                  'Belum ada aktivitas',
                                  style:
                                      Theme.of(context).textTheme.titleMedium,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Catat pembelian unit pertama. Transaksi pembelian dan penjualan akan muncul di sini.',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: AppColors.textSecondary,
                                        height: 1.4,
                                      ),
                                ),
                                const SizedBox(height: AppSpacing.md),
                                SecondaryButton(
                                  label: 'Catat pembelian',
                                  icon: Icons.add,
                                  expanded: false,
                                  onPressed: () => AppRoutes.purchase(context),
                                ),
                              ],
                            ),
                          )
                        else
                          _RecentList(transactions: recent),
                      ],
                    );

                    if (!twoColumn) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          left,
                          const SizedBox(height: AppSpacing.xxl),
                          right
                        ],
                      );
                    }
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 6, child: left),
                        const SizedBox(width: AppSpacing.xxl),
                        Expanded(flex: 5, child: right),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StockHeroCard extends StatelessWidget {
  final int stockValue;
  final int stockCount;
  final int totalUnits;

  const _StockHeroCard({
    required this.stockValue,
    required this.stockCount,
    required this.totalUnits,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      highlight: true,
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(child: AppOverline('NILAI STOK BERJALAN')),
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.inventory_2_outlined,
                    size: 18, color: AppColors.primary),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              rupiahCompact(stockValue),
              style: const TextStyle(
                fontFamily: AppTypography.display,
                fontSize: 46,
                fontWeight: FontWeight.w700,
                height: 1.0,
                color: AppColors.textPrimary,
                fontFeatures: AppTypography.tabularFigures,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            rupiah(stockValue),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                  fontFeatures: AppTypography.tabularFigures,
                ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              _HeroPill(
                  icon: Icons.two_wheeler, label: '$stockCount unit tersedia'),
              _HeroPill(
                  icon: Icons.inventory_2_outlined,
                  label: '$totalUnits unit tercatat'),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Dihitung dari harga beli dealer seluruh unit berstatus Tersedia.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.textMuted,
                  fontSize: 11.5,
                ),
          ),
        ],
      ),
    );
  }
}

class _HeroPill extends StatelessWidget {
  final IconData icon;
  final String label;

  const _HeroPill({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.background.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.outlineStrong),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.onPrimaryContainer),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontFamily: AppTypography.body,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _KpiRow extends StatelessWidget {
  final int stockCount;
  final int soldCount;
  final int totalProfit;

  const _KpiRow({
    required this.stockCount,
    required this.soldCount,
    required this.totalProfit,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: StatCard(
            label: 'Unit tersedia',
            value: '$stockCount',
            icon: Icons.two_wheeler_outlined,
            accent: AppColors.success,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: StatCard(
            label: 'Unit terjual',
            value: '$soldCount',
            icon: Icons.sell_outlined,
            accent: AppColors.info,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: StatCard(
            label: 'Laba terealisasi',
            value: rupiahCompact(totalProfit),
            icon: Icons.trending_up,
            accent: AppColors.primary,
          ),
        ),
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color accent;
  final VoidCallback onTap;

  const _QuickAction({
    required this.label,
    required this.icon,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 20, color: accent),
          ),
          const SizedBox(height: 10),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: AppTypography.body,
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _RecentList extends StatelessWidget {
  final List<DealerTransaction> transactions;

  const _RecentList({required this.transactions});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<DealerProvider>();
    return Column(
      children: [
        for (var i = 0; i < transactions.length; i++) ...[
          if (i > 0) const SizedBox(height: AppSpacing.sm),
          Builder(
            builder: (context) {
              final t = transactions[i];
              final motor =
                  p.motors.where((m) => m.id == t.motorId).firstOrNull;
              return TransactionTile(
                transaction: t,
                motor: motor,
                onTap: t.id == null
                    ? null
                    : () => AppRoutes.transactionDetail(context, t.id!),
              );
            },
          ),
        ],
      ],
    );
  }
}

class _EmbeddedTab extends StatelessWidget {
  final String title;
  final Widget child;

  const _EmbeddedTab({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(top: false, child: child),
    );
  }
}
