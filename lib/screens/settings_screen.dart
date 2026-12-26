import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_card.dart';
import '../widgets/change_password_dialog.dart';
import '../widgets/responsive.dart';
import '../widgets/section_header.dart';
import '../widgets/status_badge.dart';

/// Pengaturan aplikasi: informasi tampilan & wilayah (tema gelap, Bahasa
/// Indonesia, Rupiah), keamanan akun, dan info aplikasi.
///
/// Aplikasi berjalan lokal tanpa server notifikasi, jadi notifikasi
/// ditampilkan sebagai informasi "Nonaktif" — bukan sakelar palsu.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _changePassword(BuildContext context) async {
    final changed = await showChangePasswordDialog(context);
    if (changed == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kata sandi berhasil diubah.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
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
              maxWidth: 680,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const AppOverline('PENGATURAN'),
                  const SizedBox(height: AppSpacing.sm),
                  Text('Preferensi BIKELY', style: theme.textTheme.headlineMedium),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'BIKELY dirancang gelap dan berbahasa Indonesia. Pengaturan di bawah menjelaskan perilaku aplikasi di perangkat ini.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  const SectionHeader(title: 'Tampilan & wilayah'),
                  const SizedBox(height: AppSpacing.md),
                  const AppCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        _SettingTile(
                          icon: Icons.dark_mode_outlined,
                          title: 'Tampilan gelap',
                          subtitle: 'Tema gelap otomatis aktif di seluruh layar',
                          trailing: StatusBadge(label: 'Aktif', tone: BadgeTone.success),
                        ),
                        Divider(indent: 64),
                        _SettingTile(
                          icon: Icons.translate,
                          title: 'Bahasa',
                          subtitle: 'Bahasa antarmuka dan format tanggal',
                          trailing: _ValueText('Indonesia'),
                        ),
                        Divider(indent: 64),
                        _SettingTile(
                          icon: Icons.payments_outlined,
                          title: 'Mata uang',
                          subtitle: 'Format nominal dan ringkasan laporan',
                          trailing: _ValueText('Rupiah (Rp)'),
                        ),
                        Divider(indent: 64),
                        _SettingTile(
                          icon: Icons.notifications_none,
                          title: 'Notifikasi',
                          subtitle: 'Aplikasi lokal tanpa server push notification',
                          trailing: _ValueText('Nonaktif'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  const SectionHeader(title: 'Keamanan & aplikasi'),
                  const SizedBox(height: AppSpacing.md),
                  AppCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        _SettingTile(
                          icon: Icons.lock_reset,
                          title: 'Ubah kata sandi',
                          subtitle: 'Perbarui kata sandi akun dealer Anda',
                          trailing: const Icon(Icons.chevron_right, size: 20, color: AppColors.textMuted),
                          onTap: () => _changePassword(context),
                        ),
                        const Divider(indent: 64),
                        const _SettingTile(
                          icon: Icons.phone_android_outlined,
                          title: 'Versi aplikasi',
                          subtitle: 'BIKELY — UAS Pemrograman Mobile',
                          trailing: _ValueText('1.0.0'),
                        ),
                        const Divider(indent: 64),
                        const _SettingTile(
                          icon: Icons.storage_outlined,
                          title: 'Penyimpanan data',
                          subtitle: 'Stok & transaksi: dealer_motor.db · Akun: dealer_auth.db',
                          trailing: _ValueText('Lokal'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  SecondaryButton(
                    label: 'Kembali',
                    icon: Icons.arrow_back,
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Perubahan tema, bahasa, dan mata uang mengikuti desain bawaan aplikasi. Kata sandi disimpan sebagai hash bersalt (PBKDF2-HMAC-SHA256, 10.000 iterasi).',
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
}

class _ValueText extends StatelessWidget {
  final String value;
  const _ValueText(this.value);

  @override
  Widget build(BuildContext context) {
    return Text(
      value,
      style: const TextStyle(
        fontFamily: AppTypography.body,
        fontSize: 12.5,
        fontWeight: FontWeight.w600,
        color: AppColors.textSecondary,
      ),
    );
  }
}

class _SettingTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _SettingTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final content = Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 13),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.surfaceHigh,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: AppColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleSmall?.copyWith(fontSize: 14.5)),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(color: AppColors.textMuted, height: 1.35),
                ),
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: AppSpacing.sm),
            trailing!,
          ],
        ],
      ),
    );
    if (onTap == null) return content;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: content,
    );
  }
}
