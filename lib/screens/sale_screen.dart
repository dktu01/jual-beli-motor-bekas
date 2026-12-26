import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../app/app_routes.dart';
import '../logic/dealer_metrics.dart';
import '../logic/valuation.dart';
import '../models/motor.dart';
import '../providers/dealer_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../utils/formatters.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_card.dart';
import '../widgets/app_dialogs.dart';
import '../widgets/app_text_field.dart';
import '../widgets/info_row.dart';
import '../widgets/money_text.dart';
import '../widgets/motor_card.dart';
import '../widgets/motor_photo.dart';
import '../widgets/responsive.dart';
import '../widgets/section_header.dart';
import '../widgets/state_views.dart';

/// Form penjualan unit ("Penjualan baru").
///
/// - Hanya unit berstatus `Tersedia` yang dapat dipilih.
/// - Harga jual boleh terisi dari `targetPrice` bila sudah ditetapkan (aksi
///   terpisah), tetapi tidak pernah dihitung otomatis dari estimasi harga.
/// - Validasi akhir tetap di `DealerProvider.sellMotor`
///   (`Valuation.isSaleAllowed`, minimal 110% harga beli).
/// - Nama pembeli dikirim sebagai `note` transaksi penjualan.
class SaleScreen extends StatefulWidget {
  final int? initialMotorId;

  const SaleScreen({super.key, this.initialMotorId});

  @override
  State<SaleScreen> createState() => _SaleScreenState();
}

class _SaleScreenState extends State<SaleScreen> {
  final _form = GlobalKey<FormState>();
  final _price = TextEditingController();
  final _buyer = TextEditingController();
  int? _motorId;
  bool _initialized = false;
  bool _saving = false;
  String? _error;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    final id = widget.initialMotorId;
    if (id == null) return;
    final p = context.read<DealerProvider>();
    final m =
        p.motors.where((e) => e.id == id && e.status == 'Tersedia').firstOrNull;
    if (m != null) {
      _motorId = id;
      _price.text = m.targetPrice?.toString() ?? '';
    }
  }

  @override
  void dispose() {
    _price.dispose();
    _buyer.dispose();
    super.dispose();
  }

  void _selectMotor(int? id, List<Motor> available) {
    final motor = available.where((m) => m.id == id).firstOrNull;
    setState(() {
      _motorId = id;
      _error = null;
      // Prefill hanya dari target harga jual yang ditetapkan manual.
      _price.text = motor?.targetPrice?.toString() ?? '';
    });
  }

  Future<void> _submit(Motor selected) async {
    FocusScope.of(context).unfocus();
    setState(() => _error = null);
    if (!_form.currentState!.validate()) return;

    final price = int.parse(_price.text.trim());
    final buyer = _buyer.text.trim();
    final profit = saleProfit(salePrice: price, buyPrice: selected.buyPrice);
    final margin = marginPercent(profit, price);
    final name = motorDisplayName(selected);

    final ok = await showConfirmDialog(
      context,
      overline: 'BIKELY / PENJUALAN',
      title: 'Simpan penjualan',
      message: '$name akan ditandai Terjual dengan harga ${rupiah(price)}.'
          '${buyer.isEmpty ? '' : ' Pembeli: $buyer.'} '
          'Laba kotor unit ${rupiah(profit)} (margin ${formatPersen(margin)}%).',
      confirmLabel: 'Simpan penjualan',
    );
    if (ok != true || !mounted) return;

    setState(() => _saving = true);
    final provider = context.read<DealerProvider>();
    String? err;
    try {
      err = await provider.sellMotor(selected, price, note: buyer);
    } catch (_) {
      err = 'Transaksi penjualan gagal disimpan. Coba lagi.';
    }
    if (!mounted) return;
    if (err != null) {
      setState(() {
        _saving = false;
        _error = err;
      });
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Transaksi penjualan berhasil disimpan.')),
    );
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<DealerProvider>();
    final theme = Theme.of(context);
    final available = p.motors.where((m) => m.status == 'Tersedia').toList();
    final selected = available.where((m) => m.id == _motorId).firstOrNull;

    if (available.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Penjualan baru')),
        body: SingleChildScrollView(
          child: EmptyState(
            icon: Icons.inventory_2_outlined,
            title: 'Tidak ada stok siap dijual',
            message:
                'Semua unit sudah terjual atau stok masih kosong. Catat pembelian unit terlebih dahulu untuk mencatat penjualan.',
            actionLabel: 'Catat pembelian',
            onAction: () => AppRoutes.purchase(context),
          ),
        ),
      );
    }

    final parsedPrice = int.tryParse(_price.text.trim());
    final priceValid = parsedPrice != null && parsedPrice > 0;
    final minimum =
        selected == null ? null : Valuation.minimumSalePrice(selected.buyPrice);

    final formFields = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppDropdownField<int>(
          label: 'Unit tersedia',
          value: selected?.id,
          hint: 'Pilih unit yang akan dijual',
          items: [
            for (final m in available)
              DropdownMenuItem<int>(
                value: m.id,
                child: Text(
                  '${motorDisplayName(m)} · ${m.year}',
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ),
          ],
          validator: (value) =>
              value == null ? 'Pilih unit yang akan dijual.' : null,
          onChanged: (value) => _selectMotor(value, available),
        ),
        const SizedBox(height: AppSpacing.lg),
        if (selected != null) ...[
          _UnitSummaryCard(motor: selected),
          const SizedBox(height: AppSpacing.lg),
        ],
        AppTextField(
          label: 'Harga jual (Rp)',
          controller: _price,
          hint: selected?.targetPrice != null
              ? 'Sesuai target harga jual'
              : 'Masukkan harga jual',
          prefixText: 'Rp',
          numeric: true,
          textInputAction: TextInputAction.next,
          helperText: selected == null
              ? null
              : selected.targetPrice != null
                  ? 'Minimal ${rupiah(minimum!)}. Terisi dari target harga jual ${rupiah(selected.targetPrice!)} — boleh diubah.'
                  : 'Minimal ${rupiah(minimum!)} (110% harga beli dealer). Tidak diisi otomatis dari estimasi.',
          validator: (value) {
            final n = int.tryParse(value?.trim() ?? '');
            if (n == null || n <= 0) return 'Masukkan harga jual yang valid.';
            final provider = context.read<DealerProvider>();
            final motor =
                provider.motors.where((m) => m.id == _motorId).firstOrNull;
            if (motor != null &&
                !Valuation.isSaleAllowed(
                    buyPrice: motor.buyPrice, salePrice: n)) {
              return 'Harga jual minimal ${rupiah(Valuation.minimumSalePrice(motor.buyPrice))}.';
            }
            return null;
          },
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: AppSpacing.lg),
        AppTextField(
          label: 'Nama pembeli (opsional)',
          controller: _buyer,
          hint: 'Contoh: Budi Santoso',
          prefixIcon: Icons.person_outline,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.done,
          helperText: 'Disimpan sebagai catatan transaksi.',
        ),
      ],
    );

    final summary = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (selected != null) ...[
          _ProfitPreview(
            motor: selected,
            price: priceValid ? parsedPrice : null,
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
        if (_error != null) ...[
          InfoBanner(message: _error!, tone: BannerTone.danger),
          const SizedBox(height: AppSpacing.lg),
        ],
        PrimaryButton(
          label: _saving ? 'Menyimpan penjualan...' : 'Simpan penjualan',
          icon: Icons.point_of_sale,
          loading: _saving,
          onPressed: selected == null ? null : () => _submit(selected),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Setelah disimpan, unit ditandai Terjual dan transaksi penjualan tercatat di riwayat.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall
              ?.copyWith(color: AppColors.textMuted, height: 1.4),
        ),
      ],
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Penjualan baru')),
      body: SafeArea(
        top: false,
        child: Form(
          key: _form,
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const AppOverline('CATAT PENJUALAN'),
                    const SizedBox(height: AppSpacing.sm),
                    Text('Jual unit dari stok.',
                        style: theme.textTheme.headlineMedium),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Harga jual minimal 110% dari harga beli dealer. Harga jual tidak pernah dihitung otomatis dari estimasi harga.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        if (constraints.maxWidth < 780) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              formFields,
                              const SizedBox(height: AppSpacing.xl),
                              summary
                            ],
                          );
                        }
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 6, child: formFields),
                            const SizedBox(width: AppSpacing.xxl),
                            Expanded(flex: 5, child: summary),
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
      ),
    );
  }
}

class _UnitSummaryCard extends StatelessWidget {
  final Motor motor;

  const _UnitSummaryCard({required this.motor});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final minimum = Valuation.minimumSalePrice(motor.buyPrice);
    return AppCard(
      color: AppColors.surfaceLow,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              MotorPhoto(
                path: motorFirstPhoto(motor),
                width: 64,
                height: 64,
                iconSize: 26,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      motorDisplayName(motor),
                      style: theme.textTheme.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${motor.year} · ${formatAngka(motor.kilometers)} km · ${motor.condition}',
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          InfoRow(label: 'Harga beli dealer', value: rupiah(motor.buyPrice)),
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
            label: 'Harga jual minimum',
            value: rupiah(minimum),
            valueColor: AppColors.success,
            bold: true,
          ),
        ],
      ),
    );
  }
}

class _ProfitPreview extends StatelessWidget {
  final Motor motor;
  final int? price;

  const _ProfitPreview({required this.motor, required this.price});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final profit = price == null
        ? null
        : saleProfit(salePrice: price!, buyPrice: motor.buyPrice);
    final margin = price == null ? null : marginPercent(profit!, price!);
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppOverline('RINGKASAN UNIT'),
          const SizedBox(height: AppSpacing.sm),
          if (price == null)
            Text(
              'Masukkan harga jual untuk melihat laba kotor unit dan margin.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
                height: 1.45,
              ),
            )
          else ...[
            InfoRow(label: 'Harga jual', value: rupiah(price!)),
            InfoRow(
                label: 'Modal (harga beli dealer)',
                value: rupiah(motor.buyPrice)),
            const Divider(height: 18),
            InfoRow(
              label: 'Laba kotor unit',
              value: rupiah(profit!),
              valueColor: profit >= 0 ? AppColors.success : AppColors.error,
              bold: true,
            ),
            InfoRow(label: 'Margin', value: formatPersen(margin!), bold: true),
            if (!Valuation.isSaleAllowed(
                buyPrice: motor.buyPrice, salePrice: price!)) ...[
              const SizedBox(height: AppSpacing.sm),
              InfoBanner(
                message:
                    'Harga jual masih di bawah batas minimum ${rupiah(Valuation.minimumSalePrice(motor.buyPrice))}.',
                tone: BannerTone.warning,
              ),
            ],
          ],
        ],
      ),
    );
  }
}
