import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../utils/validators.dart';
import '../../widgets/app_buttons.dart';
import '../../widgets/app_logo.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/auth_scaffold.dart';
import '../../widgets/section_header.dart';
import '../../widgets/state_views.dart';

/// Layar pendaftaran akun dealer baru (lokal).
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _namaLengkap = TextEditingController();
  final _namaDealer = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _namaLengkap.dispose();
    _namaDealer.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() => _error = null);
    if (!_form.currentState!.validate()) return;
    final err = await context.read<AuthProvider>().register(
          namaLengkap: _namaLengkap.text,
          namaDealer: _namaDealer.text,
          email: _email.text,
          password: _password.text,
        );
    if (!mounted) return;
    if (err != null) {
      setState(() => _error = err);
      return;
    }
    // Pendaftaran berhasil → AuthGate mengganti home menjadi ruang kerja.
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final busy = context.watch<AuthProvider>().busy;
    final theme = Theme.of(context);

    return AuthScaffold(
      showBack: true,
      backTooltip: 'Kembali ke halaman masuk',
      child: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const BikelyLogo(size: 26),
            const SizedBox(height: AppSpacing.xxl),
            const AppOverline('PENDAFTARAN DEALER'),
            const SizedBox(height: AppSpacing.sm),
            Text('Buat akun dealer Anda.', style: theme.textTheme.headlineMedium),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Akun ini menjadi identitas penjual pada setiap transaksi dan tersimpan lokal di perangkat.',
              style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppSpacing.xl),
            const SectionHeader(title: 'Identitas dealer'),
            const SizedBox(height: AppSpacing.md),
            if (_error != null) ...[
              InfoBanner(message: _error!, tone: BannerTone.danger),
              const SizedBox(height: AppSpacing.lg),
            ],
            AppTextField(
              label: 'Nama lengkap admin',
              controller: _namaLengkap,
              hint: 'Contoh: Raka Pratama',
              prefixIcon: Icons.person_outline,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.name],
              validator: (value) => Validators.name(value, 'Nama lengkap'),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppTextField(
              label: 'Nama dealer',
              controller: _namaDealer,
              hint: 'Contoh: Garasi Utama',
              prefixIcon: Icons.storefront_outlined,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              validator: (value) => Validators.name(value, 'Nama dealer'),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppTextField(
              label: 'Email kerja',
              controller: _email,
              hint: 'admin@dealer.id',
              prefixIcon: Icons.alternate_email,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
              validator: Validators.email,
            ),
            const SizedBox(height: AppSpacing.xl),
            const SectionHeader(
              title: 'Keamanan akun',
              subtitle: 'Minimal 8 karakter. Kata sandi disimpan dalam bentuk hash bersalt.',
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: 'Kata sandi',
              controller: _password,
              hint: 'Buat kata sandi',
              prefixIcon: Icons.lock_outline,
              isPassword: true,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.newPassword],
              validator: (value) => Validators.password(value),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppTextField(
              label: 'Konfirmasi kata sandi',
              controller: _confirm,
              hint: 'Ulangi kata sandi',
              prefixIcon: Icons.lock_outline,
              isPassword: true,
              textInputAction: TextInputAction.done,
              validator: (value) => Validators.confirmPassword(value, _password.text),
              onFieldSubmitted: (_) => busy ? null : _submit(),
            ),
            const SizedBox(height: AppSpacing.xxl),
            PrimaryButton(
              label: busy ? 'Mendaftarkan dealer...' : 'Daftar dealer',
              icon: Icons.storefront_outlined,
              loading: busy,
              onPressed: _submit,
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Sudah punya akun?',
                  style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
                ),
                TextButton(
                  onPressed: busy ? null : () => Navigator.of(context).maybePop(),
                  child: const Text('Masuk'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
