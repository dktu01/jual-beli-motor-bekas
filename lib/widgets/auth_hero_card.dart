import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Kartu hero di layar auth: label "DEALER RESMI", tagline, dan ilustrasi
/// motor bergaya automotif (ikon + garis aksen).
class AuthHeroCard extends StatelessWidget {
  final String title;
  final String subtitle;

  const AuthHeroCard({
    super.key,
    this.title = 'Ruang kerja dealer motor bekas.',
    this.subtitle = 'Catat stok, penjualan, dan laba kotor dalam satu aplikasi.',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        borderRadius: AppRadius.lgAll,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: AppColors.heroGradient,
        ),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.40)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.12),
            blurRadius: 28,
            spreadRadius: -10,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.18),
                        borderRadius: AppRadius.pillAll,
                        border: Border.all(color: AppColors.primary.withValues(alpha: 0.45)),
                      ),
                      child: const Text(
                        'DEALER RESMI',
                        style: TextStyle(
                          fontFamily: AppTypography.body,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.4,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      title,
                      style: const TextStyle(
                        fontFamily: AppTypography.display,
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        height: 1.12,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontFamily: AppTypography.body,
                        fontSize: 13,
                        fontWeight: FontWeight.w400,
                        height: 1.4,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              _MotorBadge(),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          const _SlashDivider(),
        ],
      ),
    );
  }
}

class _MotorBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 68,
      height: 68,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.primary.withValues(alpha: 0.14),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.45)),
      ),
      child: const Icon(Icons.two_wheeler, size: 34, color: AppColors.primary),
    );
  }
}

class _SlashDivider extends StatelessWidget {
  const _SlashDivider();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < 2; i++) ...[
          if (i > 0) const SizedBox(width: 3),
          Transform(
            alignment: Alignment.center,
            transform: Matrix4.skewX(-0.45),
            child: Container(
              width: 10,
              height: 6,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(1.5),
              ),
            ),
          ),
        ],
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Container(
            height: 1,
            color: AppColors.primary.withValues(alpha: 0.22),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        const Text(
          'LOKAL · OFFLINE',
          style: TextStyle(
            fontFamily: AppTypography.body,
            fontSize: 10,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.2,
            color: AppColors.textMuted,
          ),
        ),
      ],
    );
  }
}
