import 'package:material_ui/material_ui.dart';

import '../logic/valuation.dart';
import '../models/motor.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'app_buttons.dart';
import 'app_card.dart';
import 'app_text_field.dart';
import 'money_text.dart';
import 'motor_card.dart';
import 'section_header.dart';
import 'state_views.dart';

/// Hasil dialog target harga jual.
///
/// [targetPrice] `null` berarti target dihapus. Dialog yang dibatalkan
/// mengembalikan `null` (Future), sehingga keduanya bisa dibedakan.
class TargetPriceResult {
  final int? targetPrice;
  const TargetPriceResult(this.targetPrice);
}

/// Dialog "Atur target harga jual" — penetapan manual oleh dealer, terpisah
/// dari fitur estimasi harga (tidak pernah terisi otomatis dari estimasi).
Future<TargetPriceResult?> showTargetPriceDialog(BuildContext context, {required Motor motor}) {
  return showDialog<TargetPriceResult>(
    context: context,
    builder: (_) => _TargetPriceDialog(motor: motor),
  );
}

class _TargetPriceDialog extends StatefulWidget {
  final Motor motor;
  const _TargetPriceDialog({required this.motor});

  @override
  State<_TargetPriceDialog> createState() => _TargetPriceDialogState();
}

class _TargetPriceDialogState extends State<_TargetPriceDialog> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _price;
  String? _error;

  int get _minimum => Valuation.minimumSalePrice(widget.motor.buyPrice);

  @override
  void initState() {
    super.initState();
    _price = TextEditingController(text: widget.motor.targetPrice?.toString() ?? '');
  }

  @override
  void dispose() {
    _price.dispose();
    super.dispose();
  }

  String? _validate(String? raw) {
    final text = raw?.trim() ?? '';
    if (text.isEmpty) return 'Target harga jual wajib diisi.';
    final value = int.tryParse(text);
    if (value == null || value <= 0) return 'Masukkan nominal yang valid.';
    if (value < _minimum) {
      return 'Target harga jual minimal ${rupiah(_minimum)} (110% harga beli dealer).';
    }
    return null;
  }

  void _save() {
    setState(() => _error = null);
    if (!_form.currentState!.validate()) return;
    Navigator.of(context).pop(TargetPriceResult(int.parse(_price.text.trim())));
  }

  @override
  Widget build(BuildContext context) {
    final hasExisting = widget.motor.targetPrice != null;
    return Dialog(
      insetPadding: const EdgeInsets.all(AppSpacing.xxl),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: Form(
            key: _form,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AppOverline('BIKELY / TARGET HARGA'),
                const SizedBox(height: AppSpacing.sm),
                const Text(
                  'Atur target harga jual',
                  style: TextStyle(
                    fontFamily: AppTypography.body,
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    height: 1.25,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Tetapkan target harga jual untuk ${motorDisplayName(widget.motor)} (${widget.motor.year}). '
                  'Target diisi manual oleh dealer, tidak dihitung otomatis dari estimasi, dan tidak mengubah harga beli.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                        height: 1.45,
                      ),
                ),
                const SizedBox(height: AppSpacing.lg),
                AppCard(
                  padding: const EdgeInsets.all(12),
                  color: AppColors.surfaceLow,
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'HARGA BELI DEALER',
                              style: TextStyle(
                                fontFamily: AppTypography.body,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.8,
                                color: AppColors.textMuted,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              rupiah(widget.motor.buyPrice),
                              style: const TextStyle(
                                fontFamily: AppTypography.body,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                                fontFeatures: AppTypography.tabularFigures,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'TARGET SAAT INI',
                              style: TextStyle(
                                fontFamily: AppTypography.body,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.8,
                                color: AppColors.textMuted,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              hasExisting ? rupiah(widget.motor.targetPrice!) : 'Belum ditetapkan',
                              style: TextStyle(
                                fontFamily: AppTypography.body,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: hasExisting ? AppColors.primary : AppColors.textSecondary,
                                fontFeatures: AppTypography.tabularFigures,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                if (_error != null) ...[
                  InfoBanner(message: _error!, tone: BannerTone.danger),
                  const SizedBox(height: AppSpacing.md),
                ],
                AppTextField(
                  label: 'Target harga jual (Rp)',
                  controller: _price,
                  hint: 'Contoh: 15000000',
                  prefixText: 'Rp',
                  numeric: true,
                  autofocus: true,
                  textInputAction: TextInputAction.done,
                  helperText: 'Minimal ${rupiah(_minimum)} (110% harga beli dealer).',
                  validator: _validate,
                  onFieldSubmitted: (_) => _save(),
                ),
                const SizedBox(height: AppSpacing.md),
                const InfoBanner(
                  message: 'Kartu unit & layar penjualan memakai target ini bila sudah ditetapkan. Hasil estimasi harga tidak pernah mengisi kolom ini secara otomatis.',
                  tone: BannerTone.info,
                  icon: Icons.info_outline,
                ),
                const SizedBox(height: 22),
                Row(
                  children: [
                    Expanded(
                      child: SecondaryButton(
                        label: 'Batal',
                        expanded: true,
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: PrimaryButton(
                        label: 'Simpan target',
                        expanded: true,
                        onPressed: _save,
                      ),
                    ),
                  ],
                ),
                if (hasExisting) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Center(
                    child: TextButton.icon(
                      onPressed: () => Navigator.of(context).pop(const TargetPriceResult(null)),
                      icon: const Icon(Icons.delete_outline, size: 18),
                      style: TextButton.styleFrom(foregroundColor: AppColors.onErrorContainer),
                      label: const Text('Hapus target harga'),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
