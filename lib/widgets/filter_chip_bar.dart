import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

class AppFilterChipItem {
  final String label;
  final String? count;
  final bool selected;
  final VoidCallback onTap;

  const AppFilterChipItem({
    required this.label,
    this.count,
    required this.selected,
    required this.onTap,
  });
}

/// Baris chip filter horizontal (status inventaris, jenis transaksi).
class AppFilterChipBar extends StatelessWidget {
  final List<AppFilterChipItem> items;

  const AppFilterChipBar({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const SizedBox(width: AppSpacing.sm),
            _Chip(item: items[i]),
          ],
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final AppFilterChipItem item;

  const _Chip({required this.item});

  @override
  Widget build(BuildContext context) {
    final selected = item.selected;
    return Material(
      color: selected ? AppColors.primary : AppColors.surface,
      shape: StadiumBorder(
        side: BorderSide(color: selected ? AppColors.primary : AppColors.outline),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: item.onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                item.label,
                style: TextStyle(
                  fontFamily: AppTypography.body,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  height: 1.2,
                  color: selected ? AppColors.onPrimary : AppColors.textSecondary,
                ),
              ),
              if (item.count != null) ...[
                const SizedBox(width: 6),
                Text(
                  item.count!,
                  style: TextStyle(
                    fontFamily: AppTypography.body,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                    color: selected
                        ? AppColors.onPrimary.withValues(alpha: 0.7)
                        : AppColors.textMuted,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
