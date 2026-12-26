import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/dealer_account.dart';
import '../providers/auth_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../utils/formatters.dart';
import '../utils/validators.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_card.dart';
import '../widgets/app_dialogs.dart';
import '../widgets/app_text_field.dart';
import '../widgets/change_password_dialog.dart';
import '../widgets/info_row.dart';
import '../widgets/responsive.dart';
import '../widgets/section_header.dart';
import '../widgets/state_views.dart';
import '../widgets/status_badge.dart';

/// Profil admin dealer: identitas akun, ubah profil, ubah kata sandi, keluar.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _editProfile(BuildContext context, DealerAccount account) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => _EditProfileDialog(account: account),
    );
    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profil berhasil diperbarui.')),
      );
    }
  }

  Future<void> _changePassword(BuildContext context) async {
    final changed = await showChangePasswordDialog(context);
    if (changed == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kata sandi berhasil diubah.')),
      );
    }
  }

  Future<void> _logout(BuildContext context) async {
    final ok = await showLogoutDialog(context);
    if (ok != true || !context.mounted) return;
    await context.read<AuthProvider>().logout();
    if (context.mounted) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    final account = context.watch<AuthProvider>().account;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Profil admin')),
      body: SafeArea(
        top: false,
        child: account == null
            ? const EmptyState(
                icon: Icons.person_off_outlined,
                title: 'Sesi tidak ditemukan',
                message: 'Silakan masuk kembali untuk melihat profil admin.',
              )
            : ListView(
                padding: EdgeInsets.fromLTRB(
                  context.pagePadding,
                  AppSpacing.lg,
                  context.pagePadding,
                  AppSpacing.xxxl,
                ),
                children: [
                  ContentConstraint(
                    maxWidth: 680,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: AppSpacing.sm),
                        Center(
                          child: Container(
                            width: 88,
                            height: 88,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [Color(0xFF4A2410), AppColors.primaryContainer],
                              ),
                              border: Border.all(
                                color: AppColors.primary.withValues(alpha: 0.55),
                                width: 1.4,
                              ),
                            ),
                            child: Text(
                              account.inisial,
                              style: const TextStyle(
                                fontFamily: AppTypography.display,
                                fontSize: 34,
                                fontWeight: FontWeight.w700,
                                color: AppColors.onPrimaryContainer,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Text(
                          account.namaLengkap,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineSmall,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const StatusBadge(
                              label: 'Admin dealer',
                              tone: BadgeTone.primary,
                              dot: false,
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Flexible(
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.storefront_outlined,
                                      size: 15, color: AppColors.textSecondary),
                                  const SizedBox(width: 5),
                                  Flexible(
                                    child: Text(
                                      account.namaDealer,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.bodyMedium?.copyWith(
                                        color: AppColors.textSecondary,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xxl),
                        const SectionHeader(title: 'Informasi akun'),
                        const SizedBox(height: AppSpacing.md),
                        AppCard(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          child: Column(
                            children: [
                              InfoRow(label: 'Nama lengkap', value: account.namaLengkap),
                              InfoRow(label: 'Nama dealer', value: account.namaDealer),
                              InfoRow(label: 'Email kerja', value: account.email),
                              InfoRow(
                                label: 'Bergabung sejak',
                                value: _tanggalBergabung(account.createdAt),
                              ),
                              const InfoRow(
                                label: 'Metode masuk',
                                value: 'Akun lokal · PBKDF2-HMAC-SHA256',
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xxl),
                        const SectionHeader(title: 'Aksi akun'),
                        const SizedBox(height: AppSpacing.md),
                        PrimaryButton(
                          label: 'Ubah profil',
                          icon: Icons.edit_outlined,
                          onPressed: () => _editProfile(context, account),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        SecondaryButton(
                          label: 'Ubah kata sandi',
                          icon: Icons.lock_outline,
                          onPressed: () => _changePassword(context),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        DangerButton(
                          label: 'Keluar dari BIKELY',
                          icon: Icons.logout,
                          onPressed: () => _logout(context),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Text(
                          'Akun dealer hanya tersimpan di perangkat ini. Keluar tidak menghapus data stok maupun transaksi.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.textMuted,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  static String _tanggalBergabung(String raw) {
    final date = parseIsoDate(raw);
    return date == null ? '-' : formatTanggal(date);
  }
}

class _EditProfileDialog extends StatefulWidget {
  final DealerAccount account;

  const _EditProfileDialog({required this.account});

  @override
  State<_EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<_EditProfileDialog> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _nama;
  late final TextEditingController _dealer;
  String? _error;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _nama = TextEditingController(text: widget.account.namaLengkap);
    _dealer = TextEditingController(text: widget.account.namaDealer);
  }

  @override
  void dispose() {
    _nama.dispose();
    _dealer.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() => _error = null);
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    final err = await context.read<AuthProvider>().updateProfile(
          namaLengkap: _nama.text,
          namaDealer: _dealer.text,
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
                const AppOverline('PROFIL ADMIN'),
                const SizedBox(height: AppSpacing.sm),
                const Text(
                  'Ubah profil',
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
                  'Nama lengkap tampil sebagai petugas transaksi, nama dealer tampil di ringkasan ruang kerja.',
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
                  label: 'Nama lengkap admin',
                  controller: _nama,
                  prefixIcon: Icons.person_outline,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  validator: (value) => Validators.name(value, 'Nama lengkap'),
                ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  label: 'Nama dealer',
                  controller: _dealer,
                  prefixIcon: Icons.storefront_outlined,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.done,
                  validator: (value) => Validators.name(value, 'Nama dealer'),
                  onFieldSubmitted: (_) => _saving ? null : _submit(),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Email kerja (${widget.account.email}) tidak dapat diubah.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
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
