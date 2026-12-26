import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../app/app_routes.dart';
import '../models/dealer_account.dart';
import '../providers/auth_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_card.dart';
import '../widgets/app_dialogs.dart';
import '../widgets/responsive.dart';
import '../widgets/section_header.dart';

/// Hub "Lainnya": pintu masuk ke laporan, estimasi harga, profil, dan
/// pengaturan. Frame hub tidak disediakan di desain — susunan ini mengikuti
/// keputusan yang disetujui.
class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    final ok = await showLogoutDialog(context);
    if (ok == true && context.mounted) {
      await context.read<AuthProvider>().logout();
    }
  }

  @override
  Widget build(BuildContext context) {
    final account = context.watch<AuthProvider>().account;
    final padding = context.pagePadding;

    return ListView(
      padding: EdgeInsets.fromLTRB(padding, AppSpacing.lg, padding, AppSpacing.xxxl),
      children: [
        ContentConstraint(
          maxWidth: 760,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AppOverline('RUANG KERJA'),
              const SizedBox(height: 4),
              Text('Lainnya', style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 6),
              Text(
                'Akses laporan, kalkulator estimasi, dan pengaturan akun dealer.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
              ),
              const SizedBox(height: AppSpacing.xl),
              _AccountSummary(
                account: account,
                onTap: () => AppRoutes.profile(context),
              ),
              const SizedBox(height: AppSpacing.xl),
              const AppOverline('MENU', color: AppColors.textMuted),
              const SizedBox(height: AppSpacing.sm),
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    _MenuTile(
                      icon: Icons.bar_chart_rounded,
                      title: 'Laporan laba',
                      subtitle: 'Omzet, laba kotor, margin, dan tren bulanan',
                      onTap: () => AppRoutes.reports(context),
                    ),
                    const Divider(indent: 64),
                    _MenuTile(
                      icon: Icons.calculate_outlined,
                      title: 'Estimasi harga',
                      subtitle: 'Kalkulator nilai wajar unit (read-only)',
                      onTap: () => AppRoutes.estimation(context),
                    ),
                    const Divider(indent: 64),
                    _MenuTile(
                      icon: Icons.person_outline,
                      title: 'Profil admin',
                      subtitle: 'Identitas admin dan akun dealer',
                      onTap: () => AppRoutes.profile(context),
                    ),
                    const Divider(indent: 64),
                    _MenuTile(
                      icon: Icons.settings_outlined,
                      title: 'Pengaturan',
                      subtitle: 'Tampilan, bahasa, mata uang, keamanan',
                      onTap: () => AppRoutes.settings(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              DangerButton(
                label: 'Keluar dari BIKELY',
                icon: Icons.logout,
                onPressed: () => _logout(context),
              ),
              const SizedBox(height: AppSpacing.lg),
              Center(
                child: Text(
                  'BIKELY v1.0 · Data stok, transaksi, dan akun tersimpan lokal di perangkat ini.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AccountSummary extends StatelessWidget {
  final DealerAccount? account;
  final VoidCallback onTap;

  const _AccountSummary({required this.account, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final akun = account;
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.primaryContainer,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.primary.withValues(alpha: 0.45)),
            ),
            child: Text(
              akun?.inisial ?? 'D',
              style: const TextStyle(
                fontFamily: AppTypography.body,
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.onPrimaryContainer,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  akun?.namaLengkap ?? 'Admin dealer',
                  style: Theme.of(context).textTheme.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  akun?.namaDealer ?? 'Dealer',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (akun != null && akun.email.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    akun.email,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          const Icon(Icons.chevron_right, size: 20, color: AppColors.textMuted),
        ],
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _MenuTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: AppRadius.mdAll,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.mdAll,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AppColors.primaryContainer,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, size: 19, color: AppColors.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontSize: 15)),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              const Icon(Icons.chevron_right, size: 20, color: AppColors.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}
