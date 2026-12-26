import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../app/app_routes.dart';
import '../logic/valuation.dart';
import '../models/motor.dart';
import '../providers/dealer_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../utils/validators.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_card.dart';
import '../widgets/app_dialogs.dart';
import '../widgets/app_text_field.dart';
import '../widgets/money_text.dart';
import '../widgets/photo_picker_grid.dart';
import '../widgets/responsive.dart';
import '../widgets/section_header.dart';
import '../widgets/state_views.dart';

/// Form pembelian unit baru sekaligus form ubah data unit.
///
/// - Mode tambah: menyimpan unit baru → `DealerProvider.saveMotor` otomatis
///   membuat transaksi `Beli` (business logic lama, tidak diubah).
/// - Taksiran harga di kartu hanya acuan read-only (`Valuation.estimate`);
///   harga beli dealer selalu diisi manual dan tidak pernah diisi otomatis.
/// - Target harga jual tidak diatur di sini — diatur lewat aksi terpisah di
///   Detail Unit / Estimasi harga.
class MotorFormScreen extends StatefulWidget {
  final Motor? motor;

  const MotorFormScreen({super.key, this.motor});

  @override
  State<MotorFormScreen> createState() => _MotorFormScreenState();
}

class _MotorFormScreenState extends State<MotorFormScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _brand;
  late final TextEditingController _type;
  late final TextEditingController _year;
  late final TextEditingController _km;
  late final TextEditingController _newPrice;
  late final TextEditingController _buyPrice;
  String _condition = 'Baik';
  List<String> _photos = [];

  bool _saving = false;
  bool _dirty = false;
  bool _allowPop = false;
  bool _confirmingDiscard = false;
  String? _error;

  bool get _isEdit => widget.motor != null;

  @override
  void initState() {
    super.initState();
    final m = widget.motor;
    _brand = TextEditingController(text: m?.brand ?? '');
    _type = TextEditingController(text: m?.type ?? '');
    _year = TextEditingController(text: m?.year.toString() ?? '');
    _km = TextEditingController(text: m?.kilometers.toString() ?? '');
    _newPrice = TextEditingController(text: m?.newPrice.toString() ?? '');
    _buyPrice = TextEditingController(text: m?.buyPrice.toString() ?? '');
    _condition = m?.condition ?? 'Baik';
    _photos = List.of(m?.photos ?? const []);
  }

  @override
  void dispose() {
    _brand.dispose();
    _type.dispose();
    _year.dispose();
    _km.dispose();
    _newPrice.dispose();
    _buyPrice.dispose();
    super.dispose();
  }

  void _markDirty() {
    if (!_dirty) setState(() => _dirty = true);
  }

  Future<void> _pickPhotos() async {
    try {
      final picked = await ImagePicker().pickMultiImage(imageQuality: 80);
      if (picked.isNotEmpty && mounted) {
        setState(() {
          _photos = picked.map((e) => e.path).toList();
          _dirty = true;
        });
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Galeri tidak dapat dibuka di perangkat ini.')),
      );
    }
  }

  Future<void> _finishPop([Object? result]) async {
    if (!mounted) return;
    setState(() {
      _allowPop = true;
      _dirty = false;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).pop(result);
    });
  }

  Future<void> _handleBlockedPop() async {
    if (_saving || _confirmingDiscard) return;
    _confirmingDiscard = true;
    final ok = await showConfirmDialog(
      context,
      overline: 'BIKELY / DRAF',
      title: _isEdit ? 'Buang perubahan unit?' : 'Hapus draf pembelian',
      message: _isEdit
          ? 'Perubahan yang belum disimpan akan hilang dan data unit kembali seperti semula.'
          : 'Data unit yang belum disimpan akan dibuang. Pembelian belum tercatat di stok sampai Anda menekan Simpan pembelian.',
      confirmLabel: _isEdit ? 'Buang perubahan' : 'Hapus draf',
      cancelLabel: 'Lanjut mengisi',
      destructive: true,
    );
    _confirmingDiscard = false;
    if (ok == true) await _finishPop();
  }

  @override
  Widget build(BuildContext context) {
    final nowYear = DateTime.now().year;
    final yearNum = int.tryParse(_year.text.trim());
    final kmNum = int.tryParse(_km.text.trim());
    final newPriceNum = int.tryParse(_newPrice.text.trim());
    final age = yearNum == null ? null : nowYear - yearNum;
    final canEstimate = newPriceNum != null &&
        newPriceNum > 0 &&
        kmNum != null &&
        kmNum >= 0 &&
        age != null &&
        yearNum! >= 1980 &&
        yearNum <= nowYear;
    final estimate = canEstimate
        ? Valuation.estimate(
            newPrice: newPriceNum,
            age: age < 0 ? 0 : age,
            kilometers: kmNum,
            condition: _condition,
          )
        : null;
    final soldUnit = _isEdit && widget.motor!.status != 'Tersedia';

    return PopScope(
      canPop: _allowPop || (!_dirty && !_saving),
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _handleBlockedPop();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_isEdit ? 'Ubah unit' : 'Pembelian baru'),
          leading: IconButton(
            tooltip: 'Kembali',
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
        ),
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
                  maxWidth: 820,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const AppOverline('UNIT MOTOR'),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        _isEdit ? 'Perbarui data unit dealer.' : 'Catat unit masuk ke stok dealer.',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        _isEdit
                            ? 'Perubahan disimpan ke unit ${widget.motor!.brand} ${widget.motor!.type}.'
                            : 'Unit baru langsung berstatus Tersedia dan transaksi pembelian tercatat otomatis.',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppColors.textSecondary,
                              height: 1.45,
                            ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      if (soldUnit) ...[
                        const InfoBanner(
                          message: 'Unit ini sudah terjual. Mengubah harga beli dealer akan memengaruhi laba terealisasi dan laporan secara retroaktif.',
                          tone: BannerTone.warning,
                        ),
                        const SizedBox(height: AppSpacing.lg),
                      ],
                      if (_error != null) ...[
                        InfoBanner(message: _error!, tone: BannerTone.danger),
                        const SizedBox(height: AppSpacing.lg),
                      ],
                      const SectionHeader(title: 'Identitas unit'),
                      const SizedBox(height: AppSpacing.md),
                      _responsivePair(
                        AppTextField(
                          label: 'Merek',
                          controller: _brand,
                          hint: 'Contoh: Honda',
                          prefixIcon: Icons.factory_outlined,
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.next,
                          validator: (value) => Validators.name(value, 'Merek'),
                          onChanged: (_) => _markDirty(),
                        ),
                        AppTextField(
                          label: 'Tipe / model',
                          controller: _type,
                          hint: 'Contoh: Vario 160',
                          prefixIcon: Icons.two_wheeler_outlined,
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.next,
                          validator: (value) => Validators.name(value, 'Tipe / model'),
                          onChanged: (_) => _markDirty(),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      _responsivePair(
                        AppTextField(
                          label: 'Tahun',
                          controller: _year,
                          hint: 'Contoh: 2022',
                          prefixIcon: Icons.calendar_today_outlined,
                          numeric: true,
                          textInputAction: TextInputAction.next,
                          validator: (value) {
                            final empty = Validators.required(value, 'Tahun');
                            if (empty != null) return empty;
                            final parsed = int.tryParse(value!.trim());
                            if (parsed == null) return 'Tahun harus berupa angka.';
                            if (parsed < 1980 || parsed > nowYear) {
                              return 'Tahun harus antara 1980 dan $nowYear.';
                            }
                            return null;
                          },
                          onChanged: (_) => setState(() {}),
                        ),
                        AppTextField(
                          label: 'Kilometer',
                          controller: _km,
                          hint: 'Contoh: 25000',
                          prefixIcon: Icons.speed_outlined,
                          suffixText: 'km',
                          numeric: true,
                          textInputAction: TextInputAction.next,
                          validator: (value) => Validators.nonNegativeInt(value, 'Kilometer'),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      AppDropdownField<String>(
                        label: 'Kondisi unit',
                        value: _condition,
                        helperText: 'Baik: tanpa penalti · Sedang: −5% · Buruk: −15%',
                        items: const ['Baik', 'Sedang', 'Buruk']
                            .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                            .toList(),
                        onChanged: (value) {
                          setState(() {
                            _condition = value ?? 'Baik';
                            _dirty = true;
                          });
                        },
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      const SectionHeader(
                        title: 'Harga',
                        subtitle: 'Harga beli dealer diisi manual — bukan hasil estimasi.',
                      ),
                      const SizedBox(height: AppSpacing.md),
                      _responsivePair(
                        AppTextField(
                          label: 'Harga baru (Rp)',
                          controller: _newPrice,
                          hint: 'Contoh: 20000000',
                          prefixText: 'Rp',
                          numeric: true,
                          textInputAction: TextInputAction.next,
                          helperText: 'Harga motor baru di pasaran — dipakai untuk taksiran.',
                          validator: (value) {
                            final n = int.tryParse(value?.trim() ?? '');
                            if (n == null || n <= 0) return 'Harga baru harus lebih dari 0.';
                            return null;
                          },
                          onChanged: (_) => setState(() {}),
                        ),
                        AppTextField(
                          label: 'Harga beli dealer (Rp)',
                          controller: _buyPrice,
                          hint: 'Contoh: 12000000',
                          prefixText: 'Rp',
                          numeric: true,
                          textInputAction: TextInputAction.done,
                          helperText: 'Harga aktual yang dibayar dealer. Harga jual minimal = 110% dari nilai ini.',
                          validator: (value) {
                            final n = int.tryParse(value?.trim() ?? '');
                            if (n == null || n <= 0) return 'Harga beli dealer harus lebih dari 0.';
                            return null;
                          },
                          onChanged: (_) => _markDirty(),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      _EstimatePreview(
                        estimate: estimate,
                        onOpenCalculator: () => AppRoutes.estimation(context, motorId: widget.motor?.id),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      const SectionHeader(
                        title: 'Foto unit (opsional)',
                        subtitle: 'Pilih satu atau beberapa foto dari galeri. Memilih ulang mengganti daftar foto.',
                      ),
                      const SizedBox(height: AppSpacing.md),
                      PhotoPickerGrid(
                        photos: _photos,
                        onPick: _pickPhotos,
                        onRemove: (index) {
                          if (index < 0 || index >= _photos.length) return;
                          setState(() {
                            _photos.removeAt(index);
                            _dirty = true;
                          });
                        },
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        _isEdit
                            ? 'Target harga jual diatur dari Detail Unit atau layar Estimasi harga.'
                            : 'Target harga jual dapat ditetapkan setelah unit tersimpan, lewat Detail Unit atau Estimasi harga.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
                      ),
                      const SizedBox(height: AppSpacing.xxl),
                      PrimaryButton(
                        label: _saving
                            ? 'Menyimpan...'
                            : (_isEdit ? 'Simpan perubahan' : 'Simpan pembelian'),
                        icon: Icons.save_outlined,
                        loading: _saving,
                        onPressed: _save,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      SecondaryButton(
                        label: 'Batal',
                        expanded: true,
                        onPressed: _saving ? null : () => Navigator.of(context).maybePop(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _responsivePair(Widget first, Widget second) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 620) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: first),
              const SizedBox(width: AppSpacing.lg),
              Expanded(child: second),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [first, const SizedBox(height: AppSpacing.lg), second],
        );
      },
    );
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    setState(() => _error = null);
    if (!_form.currentState!.validate()) return;

    final year = int.parse(_year.text.trim());
    final km = int.parse(_km.text.trim());
    final newPrice = int.parse(_newPrice.text.trim());
    final buyPrice = int.parse(_buyPrice.text.trim());
    final age = (DateTime.now().year - year).clamp(0, 999);
    final estimate = Valuation.estimate(
      newPrice: newPrice,
      age: age,
      kilometers: km,
      condition: _condition,
    );
    final draft = Motor(
      id: widget.motor?.id,
      brand: _brand.text.trim(),
      type: _type.text.trim(),
      year: year,
      kilometers: km,
      condition: _condition,
      newPrice: newPrice,
      buyPrice: buyPrice,
      status: widget.motor?.status ?? 'Tersedia',
      photos: List.of(_photos),
      targetPrice: widget.motor?.targetPrice,
    );
    final name = '${draft.brand} ${draft.type}';

    final ok = await showConfirmDialog(
      context,
      overline: 'BIKELY / PEMBELIAN',
      title: _isEdit ? 'Simpan perubahan unit' : 'Simpan pembelian',
      message: _isEdit
          ? 'Perubahan data $name akan disimpan. Harga beli dealer ${rupiah(buyPrice)}.'
          : '$name (${draft.year}) akan dicatat sebagai stok Tersedia dengan harga beli dealer ${rupiah(buyPrice)}. Transaksi pembelian dibuat otomatis. Taksiran harga ${rupiah(estimate)} hanya acuan dan tidak mengubah harga beli.',
      confirmLabel: _isEdit ? 'Simpan perubahan' : 'Simpan pembelian',
    );
    if (ok != true || !mounted) return;

    setState(() => _saving = true);
    try {
      await context.read<DealerProvider>().saveMotor(draft);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEdit ? 'Perubahan unit tersimpan.' : 'Pembelian unit tercatat di stok.',
          ),
        ),
      );
      await _finishPop(true);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = 'Gagal menyimpan unit. Periksa kembali data lalu coba lagi.';
      });
    }
  }
}

class _EstimatePreview extends StatelessWidget {
  final int? estimate;
  final VoidCallback onOpenCalculator;

  const _EstimatePreview({required this.estimate, required this.onOpenCalculator});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      color: AppColors.surfaceLow,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: AppColors.infoContainer,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.calculate_outlined, size: 18, color: AppColors.info),
              ),
              const SizedBox(width: AppSpacing.md),
              const Expanded(child: AppOverline('TAKSIRAN HARGA PASAR', color: AppColors.info)),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (estimate != null)
            Text(
              rupiah(estimate!),
              style: const TextStyle(
                fontFamily: AppTypography.display,
                fontSize: 32,
                fontWeight: FontWeight.w700,
                height: 1.1,
                color: AppColors.textPrimary,
                fontFeatures: AppTypography.tabularFigures,
              ),
            )
          else
            Text(
              'Lengkapi harga baru, tahun, dan kilometer untuk melihat taksiran harga.',
              style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
            ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Hanya acuan (read-only) dari rumus penyusutan 10%/tahun (maks. 70%), kilometer wajar, kondisi, dan pembulatan Rp50.000. Taksiran tidak pernah mengisi harga beli maupun target harga jual.',
            style: theme.textTheme.bodySmall?.copyWith(color: AppColors.textMuted, height: 1.4),
          ),
          const SizedBox(height: 4),
          Align(
            alignment: Alignment.centerLeft,
            child: AppTextButton(
              label: 'Buka kalkulator estimasi',
              icon: Icons.arrow_forward,
              onPressed: onOpenCalculator,
            ),
          ),
        ],
      ),
    );
  }
}
