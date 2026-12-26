import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../utils/validators.dart';
import '../../widgets/app_buttons.dart';
import '../../widgets/app_logo.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/auth_hero_card.dart';
import '../../widgets/auth_scaffold.dart';
import '../../widgets/section_header.dart';
import '../../widgets/state_views.dart';
import 'forgot_password_screen.dart';
import 'register_screen.dart';

/// Layar masuk dealer (gerbang utama sebelum mengakses ruang kerja).
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() => _error = null);
    if (!_form.currentState!.validate()) return;
    final err = await context.read<AuthProvider>().login(
          email: _email.text,
          password: _password.text,
        );
    if (!mounted) return;
    if (err != null) setState(() => _error = err);
  }

  @override
  Widget build(BuildContext context) {
    final busy = context.watch<AuthProvider>().busy;
    final theme = Theme.of(context);

    return AuthScaffold(
      child: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const BikelyLogo(size: 26),
            const SizedBox(height: AppSpacing.xxl),
            const AppOverline('AKSES DEALER'),
            const SizedBox(height: AppSpacing.sm),
            Text('Masuk ke ruang kerja dealer.', style: theme.textTheme.headlineMedium),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Gunakan akun dealer yang sudah terdaftar di perangkat ini.',
              style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppSpacing.xl),
            const AuthHeroCard(),
            const SizedBox(height: AppSpacing.xxl),
            if (_error != null) ...[
              InfoBanner(message: _error!, tone: BannerTone.danger),
              const SizedBox(height: AppSpacing.lg),
            ],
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
            const SizedBox(height: AppSpacing.lg),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                AppTextField(
                  label: 'Kata sandi',
                  controller: _password,
                  hint: 'Masukkan kata sandi',
                  prefixIcon: Icons.lock_outline,
                  isPassword: true,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.password],
                  validator: (value) => Validators.required(value, 'Kata sandi'),
                  onFieldSubmitted: (_) => busy ? null : _submit(),
                ),
                const SizedBox(height: 6),
                TextButton(
                  onPressed: busy
                      ? null
                      : () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const ForgotPasswordScreen(),
                            ),
                          ),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    minimumSize: const Size(48, 40),
                  ),
                  child: const Text('Lupa kata sandi?'),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            PrimaryButton(
              label: busy ? 'Memeriksa akun...' : 'Masuk',
              icon: Icons.login,
              loading: busy,
              onPressed: _submit,
            ),
            const SizedBox(height: AppSpacing.lg),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  'Belum punya akun dealer?',
                  style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
                ),
                TextButton(
                  onPressed: busy
                      ? null
                      : () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const RegisterScreen(),
                            ),
                          ),
                  child: const Text('Daftar dealer'),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Center(
              child: Text(
                'Data akun & stok tersimpan lokal di perangkat ini.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
