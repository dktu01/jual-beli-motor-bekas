import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../utils/validators.dart';
import '../../widgets/app_buttons.dart';
import '../../widgets/app_dialogs.dart';
import '../../widgets/app_logo.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/auth_scaffold.dart';
import '../../widgets/section_header.dart';
import '../../widgets/state_views.dart';

/// Layar lupa kata sandi: verifikasi email → dialog "Periksa email kerja" →
/// buat kata sandi baru (reset lokal, tanpa server email).
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailForm = GlobalKey<FormState>();
  final _resetForm = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  String? _verifiedEmail;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _verifyEmail() async {
    FocusScope.of(context).unfocus();
    setState(() => _error = null);
    if (!_emailForm.currentState!.validate()) return;
    final provider = context.read<AuthProvider>();
    final err = await provider.verifyEmailForReset(_email.text);
    if (!mounted) return;
    if (err != null) {
      setState(() => _error = err);
      return;
    }
    final lanjut = await showCheckEmailDialog(context, email: _email.text.trim());
    if (!mounted || lanjut != true) return;
    setState(() {
      _verifiedEmail = _email.text.trim();
      _error = null;
    });
  }

  Future<void> _reset() async {
    FocusScope.of(context).unfocus();
    setState(() => _error = null);
    if (!_resetForm.currentState!.validate()) return;
    final err = await context.read<AuthProvider>().resetPassword(
          email: _verifiedEmail!,
          newPassword: _password.text,
        );
    if (!mounted) return;
    if (err != null) {
      setState(() => _error = err);
      return;
    }
    await showInfoDialog(
      context,
      overline: 'BIKELY / KATA SANDI',
      title: 'Kata sandi diperbarui',
      message: 'Kata sandi baru untuk $_verifiedEmail sudah tersimpan. Silakan masuk kembali dengan kata sandi tersebut.',
    );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final busy = context.watch<AuthProvider>().busy;
    final theme = Theme.of(context);
    final verified = _verifiedEmail != null;

    return AuthScaffold(
      showBack: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const BikelyLogo(size: 26),
          const SizedBox(height: AppSpacing.xxl),
          const AppOverline('PEMULIHAN AKSES'),
          const SizedBox(height: AppSpacing.sm),
          Text('Lupa kata sandi?', style: theme.textTheme.headlineMedium),
          const SizedBox(height: AppSpacing.sm),
          Text(
            verified
                ? 'Email $_verifiedEmail terverifikasi. Buat kata sandi baru untuk akun dealer Anda.'
                : 'Masukkan email kerja yang terdaftar. Kami akan memverifikasi email sebelum Anda membuat kata sandi baru.',
            style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppSpacing.xl),
          if (_error != null) ...[
            InfoBanner(message: _error!, tone: BannerTone.danger),
            const SizedBox(height: AppSpacing.lg),
          ],
          if (!verified) _buildEmailStep(busy) else _buildResetStep(busy),
          const SizedBox(height: AppSpacing.lg),
          Center(
            child: TextButton.icon(
              onPressed: busy ? null : () => Navigator.of(context).maybePop(),
              icon: const Icon(Icons.arrow_back, size: 18),
              label: const Text('Kembali ke halaman masuk'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmailStep(bool busy) {
    return Form(
      key: _emailForm,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(title: 'Verifikasi email kerja'),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            label: 'Email kerja',
            controller: _email,
            hint: 'admin@dealer.id',
            prefixIcon: Icons.alternate_email,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            validator: Validators.email,
            onFieldSubmitted: (_) => busy ? null : _verifyEmail(),
          ),
          const SizedBox(height: AppSpacing.xxl),
          PrimaryButton(
            label: 'Verifikasi email',
            icon: Icons.mark_email_read_outlined,
            loading: busy,
            onPressed: _verifyEmail,
          ),
        ],
      ),
    );
  }

  Widget _buildResetStep(bool busy) {
    return Form(
      key: _resetForm,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InfoBanner(
            message: 'Verifikasi email $_verifiedEmail berhasil (simulasi lokal).',
            tone: BannerTone.success,
          ),
          const SizedBox(height: AppSpacing.lg),
          AppTextField(
            label: 'Kata sandi baru',
            controller: _password,
            hint: 'Minimal 8 karakter',
            prefixIcon: Icons.lock_outline,
            isPassword: true,
            textInputAction: TextInputAction.next,
            validator: (value) => Validators.password(value, label: 'Kata sandi baru'),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppTextField(
            label: 'Konfirmasi kata sandi baru',
            controller: _confirm,
            hint: 'Ulangi kata sandi baru',
            prefixIcon: Icons.lock_outline,
            isPassword: true,
            textInputAction: TextInputAction.done,
            validator: (value) => Validators.confirmPassword(value, _password.text),
            onFieldSubmitted: (_) => busy ? null : _reset(),
          ),
          const SizedBox(height: AppSpacing.xxl),
          PrimaryButton(
            label: busy ? 'Menyimpan kata sandi...' : 'Simpan kata sandi baru',
            icon: Icons.lock_reset,
            loading: busy,
            onPressed: _reset,
          ),
        ],
      ),
    );
  }
}
