import 'package:material_ui/material_ui.dart';

import '../models/motor.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../utils/formatters.dart';
import 'app_card.dart';
import 'money_text.dart';
import 'motor_photo.dart';
import 'status_badge.dart';

/// Helper tampilan unit — bukan bagian dari business logic.
String motorDisplayName(Motor motor) => '${motor.brand} ${motor.type}'.trim();

String motorFirstPhoto(Motor motor) => motor.photos.isEmpty ? '' : motor.photos.first;

/// Harga yang ditampilkan di kartu unit: target harga jual bila sudah
/// ditetapkan, selain itu fallback ke harga beli.
int motorEffectivePrice(Motor motor) => motor.targetPrice ?? motor.buyPrice;

BadgeTone motorStatusTone(String status) => switch (status) {
      'Tersedia' => BadgeTone.success,
      'Terjual' => BadgeTone.neutral,
      _ => BadgeTone.warning,
    };

const TextStyle _priceStyle = TextStyle(
  fontFamily: AppTypography.body,
  fontSize: 15,
  fontWeight: FontWeight.w700,
  color: AppColors.textPrimary,
  fontFeatures: AppTypography.tabularFigures,
);

/// Kartu unit untuk daftar vertikal (mobile).
class MotorListTile extends StatelessWidget {
  final Motor motor;
  final VoidCallback? onTap;

  const MotorListTile({super.key, required this.motor, this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          MotorPhoto(path: motorFirstPhoto(motor), width: 76, height: 76, iconSize: 30),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  motorDisplayName(motor),
                  style: theme.textTheme.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Text(
                  '${motor.year} · ${formatAngka(motor.kilometers)} km',
                  style: theme.textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(rupiahCompact(motorEffectivePrice(motor)), style: _priceStyle),
                    StatusBadge(label: motor.status, tone: motorStatusTone(motor.status)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          const Icon(Icons.chevron_right, size: 20, color: AppColors.textMuted),
        ],
      ),
    );
  }
}

/// Kartu unit untuk grid (tablet / layar lebar).
class MotorCard extends StatelessWidget {
  final Motor motor;
  final VoidCallback? onTap;

  const MotorCard({super.key, required this.motor, this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      onTap: onTap,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppRadius.md - 1),
            ),
            child: Stack(
              children: [
                MotorPhoto(
                  path: motorFirstPhoto(motor),
                  height: 132,
                  width: double.infinity,
                  borderRadius: BorderRadius.zero,
                  iconSize: 44,
                ),
                Positioned(
                  top: 10,
                  left: 10,
                  child: StatusBadge(label: motor.status, tone: motorStatusTone(motor.status)),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  motorDisplayName(motor),
                  style: theme.textTheme.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Text(
                  '${motor.year} · ${formatAngka(motor.kilometers)} km',
                  style: theme.textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        rupiahCompact(motorEffectivePrice(motor)),
                        style: _priceStyle.copyWith(fontSize: 16),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const Icon(Icons.chevron_right, size: 20, color: AppColors.textMuted),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
