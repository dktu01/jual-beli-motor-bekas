import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_typography.dart';

class BarChartPoint {
  final String label;
  final int value;
  final bool highlight;

  const BarChartPoint({
    required this.label,
    required this.value,
    this.highlight = false,
  });
}

/// Grafik batang sederhana untuk tren laba bulanan (tanpa dependency chart).
class MiniBarChart extends StatelessWidget {
  final List<BarChartPoint> points;
  final double height;

  const MiniBarChart({super.key, required this.points, this.height = 150});

  @override
  Widget build(BuildContext context) {
    var maxValue = 0;
    for (final point in points) {
      if (point.value > maxValue) maxValue = point.value;
    }

    return SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final point in points)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: FractionallySizedBox(
                          heightFactor: maxValue <= 0 || point.value <= 0
                              ? 0.04
                              : (point.value / maxValue).clamp(0.06, 1.0),
                          widthFactor: 0.62,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                              color: maxValue <= 0 || point.value <= 0
                                  ? AppColors.surfaceHigh
                                  : point.highlight
                                      ? AppColors.primary
                                      : AppColors.outlineStrong,
                              gradient: point.highlight && point.value > 0
                                  ? const LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [Color(0xFFFF9A4D), AppColors.primary],
                                    )
                                  : null,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      point.label,
                      maxLines: 1,
                      overflow: TextOverflow.clip,
                      style: TextStyle(
                        fontFamily: AppTypography.body,
                        fontSize: 11,
                        fontWeight: point.highlight ? FontWeight.w700 : FontWeight.w500,
                        color: point.highlight ? AppColors.textPrimary : AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Legenda kecil di bawah grafik.
class ChartLegend extends StatelessWidget {
  const ChartLegend({super.key});

  @override
  Widget build(BuildContext context) {
    Widget dot(Color color, String label) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: color, borderRadius: AppRadius.xsAll),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                fontFamily: AppTypography.body,
                fontSize: 11,
                color: AppColors.textMuted,
              ),
            ),
          ],
        );
    return Row(
      children: [
        dot(AppColors.primary, 'Bulan berjalan'),
        const SizedBox(width: 16),
        dot(AppColors.outlineStrong, 'Bulan lain'),
      ],
    );
  }
}
