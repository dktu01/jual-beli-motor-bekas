import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../logic/estimation_breakdown.dart';
import '../logic/valuation.dart';
import '../models/motor.dart';
import '../providers/dealer_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../utils/formatters.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_card.dart';
import '../widgets/app_text_field.dart';
import '../widgets/info_row.dart';
import '../widgets/money_text.dart';
import '../widgets/motor_card.dart';
import '../widgets/responsive.dart';
import '../widgets/section_header.dart';
import '../widgets/state_views.dart';
import '../widgets/target_price_dialog.dart';

/// Layar Estimasi Harga — kalkulator read-only.
///
/// Tidak menulis apa pun ke database. Penetapan target harga jual adalah aksi
/// terpisah lewat dialog [showTargetPriceDialog]; hasil estimasi tidak pernah
/// mengisi target, harga beli, atau harga jual secara otomatis.
class EstimationScreen extends StatefulWidget {
  final int? motorId;

  const EstimationScreen({super.key, this.motorId});

  @override
  State<EstimationScreen> createState() => _EstimationScreenState();
}

class _EstimationScreenState extends State<EstimationScreen> {
  final _newPrice = TextEditingController();
  final _year = TextEditingController();
  final _km = TextEditingController();
  String _condition = 'Baik';
  int? _sourceMotorId;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    final id = widget.motorId;
    if (id == null) return;
    final motor = context
        .read<DealerProvider>()
        .motors
        .where((m) => m.id == id)
        .firstOrNull;
    if (motor != null) _applyMotor(motor, notify: false);
  }

  @override
  void dispose() {
    _newPrice.dispose();
    _year.dispose();
    _km.dispose();
    super.dispose();
  }

  void _applyMotor(Motor? motor, {bool notify = true}) {
    void apply() {
      _sourceMotorId = motor?.id;
      _newPrice.text = motor?.newPrice.toString() ?? '';
      _year.text = motor?.year.toString() ?? '';
      _km.text = motor?.kilometers.toString() ?? '';
      _condition = motor?.condition ?? 'Baik';
    }

    if (notify) {
      setState(apply);
    } else {
      apply();
    }
  }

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
                ? 'Target harga jual dihapus.'
                : 'Target harga jual disimpan: ${rupiah(result.targetPrice!)}.',
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Gagal menyimpan target harga jual. Coba lagi.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<DealerProvider>();
    final theme = Theme.of(context);
    final nowYear = DateTime.now().year;

    final sourceMotor =
        p.motors.where((m) => m.id == _sourceMotorId).firstOrNull;
    final motorsWithId = p.motors.where((m) => m.id != null).toList();

    final newPrice = int.tryParse(_newPrice.text.trim());
    final year = int.tryParse(_year.text.trim());
    final km = int.tryParse(_km.text.trim());
    final inputsValid = newPrice != null &&
        newPrice > 0 &&
        year != null &&
        year >= 1980 &&
        year <= nowYear &&
        km != null;

    final calc = inputsValid
        ? EstimationBreakdown.compute(
            newPrice: newPrice,
            year: year,
            km: km,
            condition: _condition,
            nowYear: nowYear,
          )
        : null;

    return Scaffold(
      appBar: AppBar(title: const Text('Estimasi harga')),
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
              maxWidth: 880,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AppOverline('KALKULATOR NILAI WAJAR'),
                  const SizedBox(height: AppSpacing.sm),
                  Text('Estimasi harga unit',
                      style: theme.textTheme.headlineMedium),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Hitung perkiraan harga pasar motor bekas dengan rumus BIKELY. Alat ini hanya menghitung (read-only): tidak menyimpan data dan tidak mengisi harga beli maupun target harga jual secara otomatis.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppDropdownField<int>(
                    label: 'Gunakan data unit (opsional)',
                    value: sourceMotor?.id ?? 0,
                    items: [
                      const DropdownMenuItem<int>(
                        value: 0,
                        child: Text('Hitung manual (tanpa unit)'),
                      ),
                      for (final m in motorsWithId)
                        DropdownMenuItem<int>(
                          value: m.id!,
                          child: Text(
                            '${motorDisplayName(m)} · ${m.year}',
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                        ),
                    ],
                    helperText:
                        'Memilih unit hanya mengisi parameter dari data stok. Data unit tidak diubah.',
                    onChanged: (value) {
                      if (value == null || value == 0) {
                        _applyMotor(null);
                      } else {
                        _applyMotor(
                            p.motors.where((m) => m.id == value).firstOrNull);
                      }
                    },
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppCard(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const AppOverline('PARAMETER UNIT',
                            color: AppColors.textMuted),
                        const SizedBox(height: AppSpacing.md),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final wide = constraints.maxWidth >= 560;
                            final hargaBaru = AppTextField(
                              label: 'Harga baru (Rp)',
                              controller: _newPrice,
                              hint: 'Contoh: 20000000',
                              prefixText: 'Rp',
                              numeric: true,
                              textInputAction: TextInputAction.next,
                              onChanged: (_) => setState(() {}),
                            );
                            final tahun = AppTextField(
                              label: 'Tahun',
                              controller: _year,
                              hint: 'Contoh: 2022',
                              prefixIcon: Icons.calendar_today_outlined,
                              numeric: true,
                              textInputAction: TextInputAction.next,
                              helperText: 'Antara 1980 dan $nowYear.',
                              onChanged: (_) => setState(() {}),
                            );
                            final kilometer = AppTextField(
                              label: 'Kilometer',
                              controller: _km,
                              hint: 'Contoh: 25000',
                              prefixIcon: Icons.speed_outlined,
                              suffixText: 'km',
                              numeric: true,
                              textInputAction: TextInputAction.done,
                              onChanged: (_) => setState(() {}),
                            );
                            final kondisi = AppDropdownField<String>(
                              label: 'Kondisi unit',
                              value: _condition,
                              items: const ['Baik', 'Sedang', 'Buruk']
                                  .map((e) => DropdownMenuItem(
                                      value: e, child: Text(e)))
                                  .toList(),
                              onChanged: (value) =>
                                  setState(() => _condition = value ?? 'Baik'),
                            );
                            if (wide) {
                              return Column(
                                children: [
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(child: hargaBaru),
                                      const SizedBox(width: AppSpacing.lg),
                                      Expanded(child: tahun),
                                    ],
                                  ),
                                  const SizedBox(height: AppSpacing.lg),
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(child: kilometer),
                                      const SizedBox(width: AppSpacing.lg),
                                      Expanded(child: kondisi),
                                    ],
                                  ),
                                ],
                              );
                            }
                            return Column(
                              children: [
                                hargaBaru,
                                const SizedBox(height: AppSpacing.lg),
                                tahun,
                                const SizedBox(height: AppSpacing.lg),
                                kilometer,
                                const SizedBox(height: AppSpacing.lg),
                                kondisi,
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  if (calc == null)
                    AppCard(
                      color: AppColors.surfaceLow,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: AppColors.infoContainer,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.calculate_outlined,
                                size: 20, color: AppColors.info),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Hasil estimasi belum tersedia',
                                    style: theme.textTheme.titleMedium),
                                const SizedBox(height: 4),
                                Text(
                                  'Isi harga baru (lebih dari 0), tahun kendaraan (1980–$nowYear), dan kilometer untuk menghitung estimasi.',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: AppColors.textSecondary,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    )
                  else ...[
                    _ResultHero(breakdown: calc),
                    const SizedBox(height: AppSpacing.lg),
                    AppCard(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const AppOverline('RINCIAN PERHITUNGAN',
                              color: AppColors.textMuted),
                          const SizedBox(height: AppSpacing.sm),
                          InfoRow(
                              label: 'Harga motor baru',
                              value: rupiah(calc.newPrice)),
                          InfoRow(
                              label: 'Umur kendaraan',
                              value: '${calc.age} tahun (${calc.year})'),
                          InfoRow(
                            label: 'Penyusutan 10%/tahun (maks. 70%)',
                            value:
                                '−${formatPersen(calc.depreciationRate * 100)}',
                            valueColor: calc.depreciationRate > 0
                                ? AppColors.warning
                                : null,
                          ),
                          InfoRow(
                            label: 'Nilai setelah penyusutan',
                            value: rupiah(calc.afterDepreciation.round()),
                          ),
                          InfoRow(
                            label: 'Kilometer wajar (${calc.age} × 10.000)',
                            value: '${formatAngka(calc.reasonableKm)} km',
                          ),
                          InfoRow(
                              label: 'Kilometer aktual',
                              value: '${formatAngka(calc.km)} km'),
                          InfoRow(
                            label: 'Kelebihan kilometer',
                            value: '${formatAngka(calc.excessKm)} km',
                            valueColor:
                                calc.excessKm > 0 ? AppColors.warning : null,
                          ),
                          InfoRow(
                            label: 'Penalti kilometer (−Rp100.000 / 1.000 km)',
                            value: calc.kmPenalty == 0
                                ? 'Tidak ada'
                                : '−${rupiah(calc.kmPenalty)}',
                            valueColor:
                                calc.kmPenalty > 0 ? AppColors.warning : null,
                          ),
                          InfoRow(
                            label: 'Penyesuaian kondisi ($_condition)',
                            value: calc.conditionRate == 0
                                ? 'Tidak ada'
                                : '−${formatPersen(calc.conditionRate * 100)}',
                            valueColor: calc.conditionRate > 0
                                ? AppColors.warning
                                : null,
                          ),
                          InfoRow(
                            label: 'Nilai setelah penyesuaian kondisi',
                            value: rupiah(calc.afterCondition.round()),
                          ),
                          const Divider(height: 18),
                          InfoRow(
                            label: 'Dibulatkan ke Rp50.000 terdekat',
                            value: rupiah(calc.estimate),
                            valueColor: AppColors.primary,
                            bold: true,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            'Rumus: penyusutan 10%/tahun (maks. 70%), kilometer wajar = umur × 10.000, penalti Rp100.000 per 1.000 km kelebihan, kondisi Baik 0% / Sedang −5% / Buruk −15%, lalu dibulatkan ke Rp50.000 terdekat. Hasil tidak pernah negatif.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppColors.textMuted,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.xl),
                  if (sourceMotor != null)
                    AppCard(
                      color: AppColors.surfaceLow,
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const AppOverline('TARGET HARGA JUAL'),
                          const SizedBox(height: AppSpacing.sm),
                          Row(
                            children: [
                              Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: AppColors.primaryContainer,
                                  borderRadius: BorderRadius.circular(11),
                                ),
                                child: const Icon(Icons.flag_outlined,
                                    size: 19, color: AppColors.primary),
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      motorDisplayName(sourceMotor),
                                      style: theme.textTheme.titleMedium,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    Text(
                                      '${sourceMotor.year} · ${formatAngka(sourceMotor.kilometers)} km · ${sourceMotor.condition}',
                                      style:
                                          theme.textTheme.bodySmall?.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                          InfoRow(
                            label: 'Target harga jual saat ini',
                            value: sourceMotor.targetPrice != null
                                ? rupiah(sourceMotor.targetPrice!)
                                : 'Belum ditetapkan',
                            valueColor: sourceMotor.targetPrice != null
                                ? AppColors.primary
                                : AppColors.textSecondary,
                            bold: true,
                          ),
                          InfoRow(
                            label: 'Harga jual minimum (110%)',
                            value: rupiah(Valuation.minimumSalePrice(
                                sourceMotor.buyPrice)),
                            valueColor: AppColors.success,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            'Target ditetapkan manual oleh dealer dan terpisah dari perhitungan di atas. Hasil estimasi tidak pernah mengisi target harga jual secara otomatis.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppColors.textMuted,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          SecondaryButton(
                            label: sourceMotor.targetPrice == null
                                ? 'Atur target harga jual'
                                : 'Ubah target harga jual',
                            icon: Icons.flag_outlined,
                            onPressed: () => _openTargetDialog(sourceMotor),
                          ),
                        ],
                      ),
                    )
                  else
                    const InfoBanner(
                      icon: Icons.flag_outlined,
                      message:
                          'Untuk melihat atau mengatur target harga jual unit, pilih unit stok pada kolom "Gunakan data unit" di atas. Mode hitung manual tidak mengubah data unit mana pun.',
                      tone: BannerTone.info,
                    ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Estimasi tidak disimpan ke database dan tidak mengubah harga beli, target harga jual, maupun transaksi.',
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: AppColors.textMuted, height: 1.4),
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

class _ResultHero extends StatelessWidget {
  final EstimationBreakdown breakdown;

  const _ResultHero({required this.breakdown});

  @override
  Widget build(BuildContext context) {
    const dark = AppColors.onPrimary;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFF7A1A),
            AppColors.primary,
            AppColors.primaryPressed
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.28),
            blurRadius: 28,
            spreadRadius: -10,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'PERKIRAAN HARGA PASAR',
            style: AppTypography.overline
                .copyWith(color: dark.withValues(alpha: 0.72)),
          ),
          const SizedBox(height: AppSpacing.sm),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              rupiah(breakdown.estimate),
              style: const TextStyle(
                fontFamily: AppTypography.display,
                fontSize: 42,
                fontWeight: FontWeight.w700,
                height: 1.05,
                color: dark,
                fontFeatures: AppTypography.tabularFigures,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${rupiahCompact(breakdown.estimate)} · estimasi indikatif, bukan harga jual final.',
            style: TextStyle(
              fontFamily: AppTypography.body,
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: dark.withValues(alpha: 0.82),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline,
                  size: 16, color: dark.withValues(alpha: 0.8)),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Nilai ini hanya hasil perhitungan. Tidak ada data yang disimpan atau diisi otomatis ke harga beli, harga jual, maupun target harga jual.',
                  style: TextStyle(
                    fontFamily: AppTypography.body,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    height: 1.4,
                    color: dark.withValues(alpha: 0.82),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
