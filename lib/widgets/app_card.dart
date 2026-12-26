import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';

/// Kartu dasar BIKELY: permukaan gelap, border tipis, radius 16.
///
/// Varian [highlight] memakai gradasi dan glow orange untuk kartu hero
/// (nilai stok, hasil estimasi, total transaksi, dsb).
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final bool highlight;
  final Color? color;
  final BorderRadius borderRadius;
  final bool outlined;

  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.onTap,
    this.highlight = false,
    this.color,
    this.borderRadius = AppRadius.mdAll,
    this.outlined = true,
  });

  @override
  Widget build(BuildContext context) {
    final decoration = BoxDecoration(
      color: highlight ? null : (color ?? AppColors.surface),
      gradient: highlight
          ? const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: AppColors.heroGradient,
            )
          : null,
      borderRadius: borderRadius,
      border: Border.all(
        color: highlight
            ? AppColors.primary.withValues(alpha: 0.45)
            : (outlined ? AppColors.outline : Colors.transparent),
      ),
      boxShadow: highlight
          ? [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.14),
                blurRadius: 28,
                spreadRadius: -8,
                offset: const Offset(0, 10),
              ),
            ]
          : null,
    );

    final content = Padding(padding: padding, child: child);
    if (onTap == null) {
      return DecoratedBox(decoration: decoration, child: content);
    }

    return DecoratedBox(
      decoration: decoration,
      child: Material(
        color: Colors.transparent,
        borderRadius: borderRadius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(onTap: onTap, child: content),
      ),
    );
  }
}
