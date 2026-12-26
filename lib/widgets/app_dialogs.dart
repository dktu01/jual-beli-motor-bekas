import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'app_buttons.dart';
import 'section_header.dart';

/// Filter jenis transaksi (hanya menyaring tampilan, tidak mengubah data).
enum TransactionFilter { semua, pembelian, penjualan }

extension TransactionFilterX on TransactionFilter {
  String get radioLabel => switch (this) {
        TransactionFilter.semua => 'Semua transaksi',
        TransactionFilter.pembelian => 'Pembelian',
        TransactionFilter.penjualan => 'Penjualan',
      };

  String get chipLabel => switch (this) {
        TransactionFilter.semua => 'Semua',
        TransactionFilter.pembelian => 'Pembelian',
        TransactionFilter.penjualan => 'Penjualan',
      };
}

/// Dialog konfirmasi aksi (Simpan / Hapus / Keluar).
Future<bool?> showConfirmDialog(
  BuildContext context, {
  String? overline,
  required String title,
  required String message,
  String confirmLabel = 'Simpan',
  String cancelLabel = 'Batal',
  bool destructive = false,
}) {
  return showDialog<bool>(
    context: context,
    builder: (dialogContext) => _DialogFrame(
      overline: overline ?? 'KONFIRMASI AKSI',
      title: title,
      message: message,
      actions: [
        Expanded(
          child: SecondaryButton(
            label: cancelLabel,
            expanded: true,
            onPressed: () => Navigator.of(dialogContext).pop(false),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: destructive
              ? DangerButton(
                  label: confirmLabel,
                  expanded: true,
                  onPressed: () => Navigator.of(dialogContext).pop(true),
                )
              : PrimaryButton(
                  label: confirmLabel,
                  expanded: true,
                  onPressed: () => Navigator.of(dialogContext).pop(true),
                ),
        ),
      ],
    ),
  );
}

/// Dialog "Periksa email kerja" pada alur lupa kata sandi.
///
/// Aplikasi berjalan lokal tanpa server email, sehingga langkah verifikasi
/// disimulasikan: pengguna mengonfirmasi lalu diarahkan membuat kata sandi baru.
Future<bool?> showCheckEmailDialog(BuildContext context, {required String email}) {
  return showDialog<bool>(
    context: context,
    builder: (dialogContext) => _DialogFrame(
      overline: 'BIKELY / VERIFIKASI EMAIL',
      title: 'Periksa email kerja',
      message: 'Tautan verifikasi dikirim ke $email. Karena BIKELY berjalan lokal tanpa server email, verifikasi disimulasikan di perangkat ini. Lanjutkan untuk membuat kata sandi baru.',
      actions: [
        Expanded(
          child: SecondaryButton(
            label: 'Batal',
            expanded: true,
            onPressed: () => Navigator.of(dialogContext).pop(false),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: PrimaryButton(
            label: 'Lanjut verifikasi',
            expanded: true,
            onPressed: () => Navigator.of(dialogContext).pop(true),
          ),
        ),
      ],
    ),
  );
}

/// Dialog konfirmasi keluar dari akun.
Future<bool?> showLogoutDialog(BuildContext context) {
  return showConfirmDialog(
    context,
    overline: 'BIKELY / SESI',
    title: 'Keluar dari BIKELY',
    message: 'Anda perlu masuk kembali untuk mengelola stok dan transaksi. Data motor serta transaksi tetap tersimpan di perangkat ini.',
    confirmLabel: 'Keluar',
    destructive: true,
  );
}

/// Dialog pemberitahuan satu tombol.
Future<void> showInfoDialog(
  BuildContext context, {
  String overline = 'PEMBERITAHUAN',
  required String title,
  required String message,
  String buttonLabel = 'Mengerti',
}) {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => _DialogFrame(
      overline: overline,
      title: title,
      message: message,
      actions: [
        PrimaryButton(
          label: buttonLabel,
          expanded: true,
          onPressed: () => Navigator.of(dialogContext).pop(),
        ),
      ],
    ),
  );
}

/// Dialog filter transaksi (radio: Semua / Pembelian / Penjualan).
Future<TransactionFilter?> showTransactionFilterDialog(
  BuildContext context,
  TransactionFilter current,
) {
  var temp = current;
  return showDialog<TransactionFilter>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (context, setDialogState) => _DialogFrame(
        overline: 'BIKELY / RUANG KERJA',
        title: 'Filter transaksi',
        message: 'Pilih jenis transaksi untuk mempersempit riwayat.',
        actions: [
          Expanded(
            child: SecondaryButton(
              label: 'Batal',
              expanded: true,
              onPressed: () => Navigator.of(dialogContext).pop(),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: PrimaryButton(
              label: 'Terapkan',
              expanded: true,
              onPressed: () => Navigator.of(dialogContext).pop(temp),
            ),
          ),
        ],
        extra: Column(
          children: [
            const SizedBox(height: AppSpacing.md),
            for (final filter in TransactionFilter.values)
              _RadioRow(
                label: filter.radioLabel,
                selected: temp == filter,
                onTap: () => setDialogState(() => temp = filter),
              ),
          ],
        ),
      ),
    ),
  );
}

class _RadioRow extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _RadioRow({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.xsAll,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        child: Row(
          children: [
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              size: 20,
              color: selected ? AppColors.primary : AppColors.textMuted,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                label,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                      color: selected ? AppColors.textPrimary : AppColors.textSecondary,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DialogFrame extends StatelessWidget {
  final String overline;
  final String title;
  final String message;
  final List<Widget> actions;
  final Widget? extra;

  const _DialogFrame({
    required this.overline,
    required this.title,
    required this.message,
    required this.actions,
    this.extra,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Dialog(
      insetPadding: const EdgeInsets.all(AppSpacing.xxl),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppOverline(overline),
              const SizedBox(height: AppSpacing.sm),
              Text(
                title,
                style: const TextStyle(
                  fontFamily: AppTypography.body,
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  height: 1.25,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                message,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                  height: 1.45,
                ),
              ),
              if (extra != null) extra!,
              const SizedBox(height: 22),
              Row(children: actions),
            ],
          ),
        ),
      ),
    );
  }
}
