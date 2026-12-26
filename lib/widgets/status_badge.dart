import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';

enum BadgeTone { neutral, primary, success, warning, danger, info }

/// Badge pill untuk status unit (Tersedia/Terjual), kondisi, atau jenis transaksi.
class StatusBadge extends StatelessWidget {
  final String label;
  final BadgeTone tone;
  final bool dot;

  const StatusBadge({
    super.key,
    required this.label,
    this.tone = BadgeTone.neutral,
    this.dot = true,
  });

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = switch (tone) {
      BadgeTone.primary => (AppColors.primaryContainer, AppColors.onPrimaryContainer),
      BadgeTone.success => (AppColors.successContainer, AppColors.success),
      BadgeTone.warning => (AppColors.warningContainer, AppColors.warning),
      BadgeTone.danger => (AppColors.errorContainer, AppColors.onErrorContainer),
      BadgeTone.info => (AppColors.infoContainer, AppColors.info),
      BadgeTone.neutral => (AppColors.surfaceHigh, AppColors.textSecondary),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: AppRadius.pillAll,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dot) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: foreground, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Barlow',
              fontSize: 11,
              fontWeight: FontWeight.w600,
              height: 1.2,
              letterSpacing: 0.2,
              color: foreground,
            ),
          ),
        ],
      ),
    );
  }
}
