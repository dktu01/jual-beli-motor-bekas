import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../utils/validators.dart';
import 'app_buttons.dart';
import 'app_text_field.dart';
import 'section_header.dart';
import 'state_views.dart';

/// Dialog ubah kata sandi dari halaman profil/pengaturan.
/// Mengembalikan `true` bila kata sandi berhasil diubah.
Future<bool?> showChangePasswordDialog(BuildContext context) {
  return showDialog<bool>(
    context: context,
    builder: (_) => const _ChangePasswordDialog(),
  );
}

class _ChangePasswordDialog extends StatefulWidget {
  const _ChangePasswordDialog();

  @override
  State<_ChangePasswordDialog> createState() => _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends State<_ChangePasswordDialog> {
  final _form = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _confirm = TextEditingController();
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() => _error = null);
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    final err = await context.read<AuthProvider>().changePassword(
          currentPassword: _current.text,
          newPassword: _next.text,
        );
    if (!mounted) return;
    if (err != null) {
      setState(() {
        _saving = false;
        _error = err;
      });
      return;
    }
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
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
                const AppOverline('KEAMANAN AKUN'),
                const SizedBox(height: AppSpacing.sm),
                const Text(
                  'Ubah kata sandi',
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
                  'Masukkan kata sandi saat ini, lalu tentukan kata sandi baru minimal 8 karakter.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                        height: 1.45,
                      ),
                ),
                const SizedBox(height: AppSpacing.lg),
                if (_error != null) ...[
                  InfoBanner(message: _error!, tone: BannerTone.danger),
                  const SizedBox(height: AppSpacing.md),
                ],
                AppTextField(
                  label: 'Kata sandi saat ini',
                  controller: _current,
                  hint: 'Masukkan kata sandi saat ini',
                  prefixIcon: Icons.lock_outline,
                  isPassword: true,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.password],
                  validator: (value) => Validators.required(value, 'Kata sandi saat ini'),
                ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  label: 'Kata sandi baru',
                  controller: _next,
                  hint: 'Minimal 8 karakter',
                  prefixIcon: Icons.lock_reset,
                  isPassword: true,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.newPassword],
                  validator: (value) => Validators.password(value, label: 'Kata sandi baru'),
                ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  label: 'Konfirmasi kata sandi baru',
                  controller: _confirm,
                  hint: 'Ulangi kata sandi baru',
                  prefixIcon: Icons.lock_outline,
                  isPassword: true,
                  textInputAction: TextInputAction.done,
                  validator: (value) => Validators.confirmPassword(value, _next.text),
                  onFieldSubmitted: (_) => _saving ? null : _submit(),
                ),
                const SizedBox(height: 22),
                Row(
                  children: [
                    Expanded(
                      child: SecondaryButton(
                        label: 'Batal',
                        expanded: true,
                        onPressed: _saving ? null : () => Navigator.of(context).pop(false),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: PrimaryButton(
                        label: _saving ? 'Menyimpan...' : 'Simpan',
                        loading: _saving,
                        expanded: true,
                        onPressed: _submit,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
