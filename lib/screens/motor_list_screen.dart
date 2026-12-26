import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../app/app_routes.dart';
import '../models/motor.dart';
import '../providers/dealer_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_card.dart';
import '../widgets/filter_chip_bar.dart';
import '../widgets/motor_card.dart';
import '../widgets/responsive.dart';
import '../widgets/search_field.dart';
import '../widgets/section_header.dart';
import '../widgets/state_views.dart';

enum _MotorSort { terbaru, hargaTertinggi, hargaTerendah, tahunTerbaru }

extension on _MotorSort {
  String get label => switch (this) {
        _MotorSort.terbaru => 'Terbaru ditambahkan',
        _MotorSort.hargaTertinggi => 'Harga tertinggi',
        _MotorSort.hargaTerendah => 'Harga terendah',
        _MotorSort.tahunTerbaru => 'Tahun terbaru',
      };
}

/// Tab Stok: daftar unit dengan pencarian, filter status, dan urutan.
///
/// Kartu menampilkan `targetPrice ?? buyPrice` (lihat [motorEffectivePrice]).
class MotorListScreen extends StatefulWidget {
  const MotorListScreen({super.key});

  @override
  State<MotorListScreen> createState() => _MotorListScreenState();
}

class _MotorListScreenState extends State<MotorListScreen> {
  final _search = TextEditingController();
  String _status = 'Semua';
  _MotorSort _sort = _MotorSort.terbaru;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  int _compare(Motor a, Motor b) {
    final result = switch (_sort) {
      _MotorSort.terbaru => (b.id ?? 0).compareTo(a.id ?? 0),
      _MotorSort.hargaTertinggi => motorEffectivePrice(b).compareTo(motorEffectivePrice(a)),
      _MotorSort.hargaTerendah => motorEffectivePrice(a).compareTo(motorEffectivePrice(b)),
      _MotorSort.tahunTerbaru => b.year.compareTo(a.year),
    };
    if (result != 0) return result;
    return (b.id ?? 0).compareTo(a.id ?? 0);
  }

  void _resetFilter() {
    _search.clear();
    setState(() {
      _queryText = '';
      _status = 'Semua';
    });
  }

  String _queryText = '';

  @override
  Widget build(BuildContext context) {
    final p = context.watch<DealerProvider>();
    final padding = context.pagePadding;

    if (p.loading && p.motors.isEmpty) {
      return const LoadingState(label: 'Memuat stok unit...');
    }
    if (p.error != null && p.motors.isEmpty && !p.loading) {
      return ErrorState(message: p.error!, onRetry: () => p.initialize());
    }

    final total = p.motors.length;
    final tersedia = p.motors.where((m) => m.status == 'Tersedia').length;
    final terjual = p.motors.where((m) => m.status == 'Terjual').length;

    final query = _queryText.trim().toLowerCase();
    final filtered = p.motors.where((m) {
      if (_status != 'Semua' && m.status != _status) return false;
      if (query.isEmpty) return true;
      final haystack = '${m.brand} ${m.type} ${m.year} ${m.condition}'.toLowerCase();
      return haystack.contains(query);
    }).toList()
      ..sort(_compare);

    final hasActiveFilter = _status != 'Semua' || query.isNotEmpty;

    return RefreshIndicator(
      onRefresh: () => context.read<DealerProvider>().refresh(),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(padding, AppSpacing.lg, padding, AppSpacing.xxxl),
        children: [
          ContentConstraint(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const AppOverline('STOK UNIT'),
                          const SizedBox(height: 4),
                          Text('Inventaris', style: Theme.of(context).textTheme.headlineMedium),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    PrimaryButton(
                      label: 'Tambah unit',
                      icon: Icons.add,
                      expanded: false,
                      onPressed: () => AppRoutes.purchase(context),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                if (p.error != null) ...[
                  InfoBanner(message: 'Gagal memuat ulang stok: ${p.error}', tone: BannerTone.warning),
                  const SizedBox(height: AppSpacing.md),
                ],
                Row(
                  children: [
                    Expanded(
                      child: AppSearchField(
                        controller: _search,
                        hint: 'Cari merek, tipe, atau tahun',
                        onChanged: (value) => setState(() => _queryText = value),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    PopupMenuButton<_MotorSort>(
                      tooltip: 'Urutkan unit',
                      initialValue: _sort,
                      onSelected: (value) => setState(() => _sort = value),
                      color: AppColors.surfaceHigh,
                      shape: const RoundedRectangleBorder(
                        borderRadius: AppRadius.mdAll,
                        side: BorderSide(color: AppColors.outline),
                      ),
                      itemBuilder: (context) => [
                        for (final option in _MotorSort.values)
                          PopupMenuItem<_MotorSort>(
                            value: option,
                            child: Row(
                              children: [
                                Icon(
                                  option == _sort
                                      ? Icons.radio_button_checked
                                      : Icons.radio_button_off,
                                  size: 18,
                                  color: option == _sort ? AppColors.primary : AppColors.textMuted,
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  option.label,
                                  style: TextStyle(
                                    fontFamily: AppTypography.body,
                                    fontSize: 14,
                                    fontWeight: option == _sort ? FontWeight.w600 : FontWeight.w400,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                      child: Container(
                        width: 48,
                        height: 50,
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: AppRadius.smAll,
                          border: Border.all(color: AppColors.outline),
                        ),
                        child: const Icon(Icons.swap_vert, size: 20, color: AppColors.textSecondary),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                AppFilterChipBar(
                  items: [
                    AppFilterChipItem(
                      label: 'Semua',
                      count: '$total',
                      selected: _status == 'Semua',
                      onTap: () => setState(() => _status = 'Semua'),
                    ),
                    AppFilterChipItem(
                      label: 'Tersedia',
                      count: '$tersedia',
                      selected: _status == 'Tersedia',
                      onTap: () => setState(() => _status = 'Tersedia'),
                    ),
                    AppFilterChipItem(
                      label: 'Terjual',
                      count: '$terjual',
                      selected: _status == 'Terjual',
                      onTap: () => setState(() => _status = 'Terjual'),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                if (total == 0)
                  AppCard(
                    color: AppColors.surfaceLow,
                    child: EmptyState(
                      icon: Icons.two_wheeler_outlined,
                      title: 'Belum ada unit di stok',
                      message: 'Catat pembelian motor pertama untuk mulai mengelola inventaris dealer.',
                      actionLabel: 'Catat pembelian',
                      onAction: () => AppRoutes.purchase(context),
                    ),
                  )
                else if (filtered.isEmpty)
                  AppCard(
                    color: AppColors.surfaceLow,
                    child: EmptyState(
                      icon: Icons.search_off,
                      title: 'Unit tidak ditemukan',
                      message: 'Tidak ada unit yang cocok dengan pencarian atau filter status saat ini.',
                      actionLabel: 'Reset pencarian',
                      onAction: _resetFilter,
                    ),
                  )
                else ...[
                  SectionHeader(
                    title: '${filtered.length} unit',
                    subtitle: hasActiveFilter
                        ? 'Ditampilkan sesuai pencarian & filter'
                        : 'Urut: ${_sort.label.toLowerCase()}',
                  ),
                  const SizedBox(height: AppSpacing.md),
                  if (context.isCompact)
                    Column(
                      children: [
                        for (final motor in filtered) ...[
                          MotorListTile(
                            motor: motor,
                            onTap: motor.id == null
                                ? null
                                : () => AppRoutes.motorDetail(context, motor.id!),
                          ),
                          if (motor != filtered.last) const SizedBox(height: 10),
                        ],
                      ],
                    )
                  else
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final columns = gridColumnsFor(
                          constraints.maxWidth,
                          minItemWidth: 220,
                          max: 3,
                        );
                        const gap = AppSpacing.md;
                        final itemWidth =
                            (constraints.maxWidth - (columns - 1) * gap) / columns;
                        return Wrap(
                          spacing: gap,
                          runSpacing: gap,
                          children: [
                            for (final motor in filtered)
                              SizedBox(
                                width: itemWidth,
                                child: MotorCard(
                                  motor: motor,
                                  onTap: motor.id == null
                                      ? null
                                      : () => AppRoutes.motorDetail(context, motor.id!),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
