import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../app/app_routes.dart';
import '../logic/valuation.dart';
import '../models/motor.dart';
import '../providers/dealer_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../utils/formatters.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_card.dart';
import '../widgets/app_dialogs.dart';
import '../widgets/info_row.dart';
import '../widgets/money_text.dart';
import '../widgets/motor_card.dart';
import '../widgets/motor_photo.dart';
import '../widgets/responsive.dart';
import '../widgets/section_header.dart';
import '../widgets/state_views.dart';
import '../widgets/status_badge.dart';
import '../widgets/target_price_dialog.dart';

/// Detail satu unit motor: galeri foto, spesifikasi, harga & target, serta
/// aksi jual, estimasi, atur target harga jual, ubah, dan hapus.
class MotorDetailScreen extends StatefulWidget {
  final int motorId;

  const MotorDetailScreen({super.key, required this.motorId});

  @override
  State<MotorDetailScreen> createState() => _MotorDetailScreenState();
}

class _MotorDetailScreenState extends State<MotorDetailScreen> {
  int _photoIndex = 0;
  bool _deleting = false;

  BadgeTone _conditionTone(String condition) => switch (condition.toLowerCase()) {
        'baik' => BadgeTone.success,
        'sedang' => BadgeTone.warning,
        'buruk' => BadgeTone.danger,
        _ => BadgeTone.neutral,
      };

  Future<void> _openTargetDialog(Motor motor) async {
    final result = await showTargetPriceDialog(context, motor: motor);
    if (result == null || !mounted) return;
    try {
      await context.read<DealerProvider>().saveMotor(
            motor.copyWith(
              targetPrice: result.targetPrice,
              clearTargetPrice: result.targetPrice == null,
            ),
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result.targetPrice == null
                ? 'Target harga jual dihapus. Kartu unit kembali memakai harga beli.'
                : 'Target harga jual disimpan: ${rupiah(result.targetPrice!)}.',
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal menyimpan target harga jual. Coba lagi.')),
      );
    }
  }

  Future<void> _deleteMotor(Motor motor) async {
    final ok = await showConfirmDialog(
      context,
      overline: 'BIKELY / UNIT',
      title: 'Hapus unit ${motorDisplayName(motor)}?',
      message: motor.status == 'Tersedia'
          ? 'Unit akan dihapus dari stok. Tindakan ini tidak dapat dibatalkan.'
          : 'Unit beserta seluruh riwayat transaksinya akan dihapus permanen. Tindakan ini tidak dapat dibatalkan.',
      confirmLabel: 'Hapus unit',
      destructive: true,
    );
    if (ok != true || !mounted || motor.id == null) return;
    setState(() => _deleting = true);
    try {
      await context.read<DealerProvider>().deleteMotor(motor.id!);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${motorDisplayName(motor)} dihapus dari stok.')),
      );
      Navigator.of(context).pop();
    } catch (_) {
      if (!mounted) return;
      setState(() => _deleting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal menghapus unit. Coba lagi.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<DealerProvider>();
    final motor = p.motors.where((m) => m.id == widget.motorId).firstOrNull;

    if (motor == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail unit')),
        body: EmptyState(
          icon: Icons.search_off,
          title: 'Unit tidak ditemukan',
          message: 'Unit mungkin sudah dihapus dari stok dealer.',
          actionLabel: 'Kembali',
          onAction: () => Navigator.of(context).maybePop(),
        ),
      );
    }

    final theme = Theme.of(context);
    final minimum = Valuation.minimumSalePrice(motor.buyPrice);
    final tersedia = motor.status == 'Tersedia';

    final gallery = _PhotoGallery(
      photos: motor.photos,
      index: _photoIndex,
      height: context.isCompact ? 230 : 300,
      onChanged: (value) => setState(() => _photoIndex = value),
    );

    final identity = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(motorDisplayName(motor), style: theme.textTheme.headlineMedium),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            StatusBadge(
              label: motor.status,
              tone: motorStatusTone(motor.status),
            ),
            StatusBadge(
              label: 'Kondisi ${motor.condition}',
              tone: _conditionTone(motor.condition),
              dot: false,
            ),
            if (motor.targetPrice != null)
              const StatusBadge(label: 'Target ditetapkan', tone: BadgeTone.primary, dot: false),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        const AppOverline('SPESIFIKASI', color: AppColors.textMuted),
        const SizedBox(height: AppSpacing.sm),
        SpecGrid(
          items: [
            SpecTile(label: 'Tahun', value: '${motor.year}'),
            SpecTile(label: 'Kilometer', value: '${formatAngka(motor.kilometers)} km'),
            SpecTile(label: 'Kondisi', value: motor.condition),
            SpecTile(label: 'Harga baru', value: rupiah(motor.newPrice)),
          ],
        ),
      ],
    );

    final priceCard = AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppOverline('HARGA & TARGET'),
          const SizedBox(height: AppSpacing.sm),
          InfoRow(
            label: 'Harga beli dealer',
            value: rupiah(motor.buyPrice),
          ),
          InfoRow(
            label: 'Harga jual minimum (110%)',
            value: rupiah(minimum),
            valueColor: AppColors.success,
          ),
          InfoRow(
            label: 'Target harga jual',
            value: motor.targetPrice != null ? rupiah(motor.targetPrice!) : 'Belum ditetapkan',
            valueColor: motor.targetPrice != null ? AppColors.primary : AppColors.textSecondary,
            bold: true,
          ),
          const Divider(height: 20),
          InfoRow(
            label: 'Harga di kartu stok',
            value: rupiah(motorEffectivePrice(motor)),
            bold: true,
          ),
          const SizedBox(height: AppSpacing.xs),
          Align(
            alignment: Alignment.centerLeft,
            child: AppTextButton(
              label: motor.targetPrice == null ? 'Atur target harga jual' : 'Ubah target harga jual',
              icon: Icons.flag_outlined,
              onPressed: () => _openTargetDialog(motor),
            ),
          ),
          Text(
            'Kartu stok menampilkan target harga jual bila sudah ditetapkan, selain itu harga beli. Target diatur manual dan tidak terisi otomatis dari estimasi.',
            style: theme.textTheme.bodySmall?.copyWith(color: AppColors.textMuted, height: 1.4),
          ),
        ],
      ),
    );

    final actions = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!tersedia) ...[
          const InfoBanner(
            message: 'Unit ini sudah terjual. Riwayat penjualan tersimpan di tab Transaksi.',
            tone: BannerTone.info,
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        if (tersedia) ...[
          PrimaryButton(
            label: 'Jual unit ini',
            icon: Icons.sell_outlined,
            onPressed: () => AppRoutes.sale(context, initialMotorId: motor.id),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        SecondaryButton(
          label: 'Hitung estimasi harga',
          icon: Icons.calculate_outlined,
          onPressed: () => AppRoutes.estimation(context, motorId: motor.id),
        ),
        const SizedBox(height: AppSpacing.md),
        SecondaryButton(
          label: 'Ubah data unit',
          icon: Icons.edit_outlined,
          onPressed: () => AppRoutes.purchase(context, motor: motor),
        ),
        const SizedBox(height: AppSpacing.md),
        DangerButton(
          label: _deleting ? 'Menghapus...' : 'Hapus unit',
          icon: Icons.delete_outline,
          loading: _deleting,
          onPressed: () => _deleteMotor(motor),
        ),
      ],
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail unit'),
        actions: [
          IconButton(
            tooltip: 'Ubah data unit',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => AppRoutes.purchase(context, motor: motor),
          ),
          IconButton(
            tooltip: 'Hapus unit',
            icon: const Icon(Icons.delete_outline, color: AppColors.onErrorContainer),
            onPressed: () => _deleteMotor(motor),
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
      ),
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
              maxWidth: 1000,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth < 780) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        gallery,
                        const SizedBox(height: AppSpacing.lg),
                        identity,
                        const SizedBox(height: AppSpacing.xl),
                        priceCard,
                        const SizedBox(height: AppSpacing.xl),
                        const SectionHeader(title: 'Aksi unit'),
                        const SizedBox(height: AppSpacing.md),
                        actions,
                      ],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 6,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [gallery, const SizedBox(height: AppSpacing.lg), identity],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xxl),
                      Expanded(
                        flex: 5,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [priceCard, const SizedBox(height: AppSpacing.lg), actions],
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

class _PhotoGallery extends StatelessWidget {
  final List<String> photos;
  final int index;
  final double height;
  final ValueChanged<int> onChanged;

  const _PhotoGallery({
    required this.photos,
    required this.index,
    required this.height,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final count = photos.isEmpty ? 1 : photos.length;
    final active = index.clamp(0, count - 1);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: AppRadius.mdAll,
          child: SizedBox(
            height: height,
            child: Stack(
              children: [
                Positioned.fill(
                  child: PageView.builder(
                    itemCount: count,
                    onPageChanged: onChanged,
                    itemBuilder: (context, i) => MotorPhoto(
                      path: photos.isEmpty ? null : photos[i],
                      borderRadius: BorderRadius.zero,
                      iconSize: 64,
                    ),
                  ),
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppColors.background.withValues(alpha: 0.72),
                      borderRadius: AppRadius.pillAll,
                      border: Border.all(color: AppColors.outline),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.photo_camera_outlined, size: 13, color: AppColors.textSecondary),
                        const SizedBox(width: 5),
                        Text(
                          photos.isEmpty ? 'Belum ada foto' : '${active + 1} / $count',
                          style: const TextStyle(
                            fontFamily: AppTypography.body,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (count > 1) ...[
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              for (var i = 0; i < count && i < 8; i++) ...[
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: i == active ? 18 : 6,
                  height: 6,
                  margin: const EdgeInsets.only(right: 5),
                  decoration: BoxDecoration(
                    color: i == active ? AppColors.primary : AppColors.outlineStrong,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ],
              if (count > 8)
                Text(
                  '+${count - 8} foto',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
