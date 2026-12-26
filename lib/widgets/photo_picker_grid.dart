import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import 'motor_photo.dart';

/// Pemilih foto unit: menampilkan thumbnail foto terpilih + tombol galeri.
class PhotoPickerGrid extends StatelessWidget {
  final List<String> photos;
  final VoidCallback onPick;
  final ValueChanged<int>? onRemove;

  const PhotoPickerGrid({
    super.key,
    required this.photos,
    required this.onPick,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (photos.isEmpty) {
      return Material(
        color: AppColors.surfaceLow,
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadius.smAll,
          side: BorderSide(color: AppColors.outline),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPick,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.xl),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: AppColors.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.add_photo_alternate_outlined, size: 20, color: AppColors.primary),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Tambah foto unit (opsional)', style: theme.textTheme.titleSmall),
                      const SizedBox(height: 2),
                      Text(
                        'Pilih satu atau beberapa foto dari galeri',
                        style: theme.textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, size: 20, color: AppColors.textMuted),
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 104,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: photos.length,
            separatorBuilder: (context, index) => const SizedBox(width: AppSpacing.sm),
            itemBuilder: (context, index) => SizedBox(
              width: 104,
              height: 104,
              child: Stack(
                children: [
                  Positioned.fill(child: MotorPhoto(path: photos[index], iconSize: 30)),
                  if (onRemove != null)
                    Positioned(
                      top: 6,
                      right: 6,
                      child: Material(
                        color: AppColors.background.withValues(alpha: 0.8),
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () => onRemove!(index),
                          child: const Padding(
                            padding: EdgeInsets.all(4),
                            child: Icon(Icons.close, size: 14, color: AppColors.textPrimary),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        TextButton.icon(
          onPressed: onPick,
          icon: const Icon(Icons.add_photo_alternate_outlined, size: 18),
          label: Text('Ganti foto (${photos.length} dipilih)'),
        ),
      ],
    );
  }
}
