import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// Logo BIKELY: tanda `//` orange + wordmark putih.
class BikelyLogo extends StatelessWidget {
  final double size;
  final bool showWordmark;

  const BikelyLogo({super.key, this.size = 24, this.showWordmark = true});

  @override
  Widget build(BuildContext context) {
    final mark = CustomPaint(
      size: Size(size * 1.25, size),
      painter: _SlashMarkPainter(),
    );
    if (!showWordmark) return mark;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        mark,
        SizedBox(width: size * 0.38),
        Text(
          'BIKELY',
          style: TextStyle(
            fontFamily: AppTypography.display,
            fontSize: size * 1.2,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.4,
            height: 1.0,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

class _SlashMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.fill;

    final h = size.height;
    final w = size.width;
    final barWidth = w * 0.30;
    final gap = w * 0.16;
    final skew = w - (barWidth * 2) - gap;

    Path bar(double x) => Path()
      ..moveTo(x, h)
      ..lineTo(x + skew, 0)
      ..lineTo(x + skew + barWidth, 0)
      ..lineTo(x + barWidth, h)
      ..close();

    canvas.drawPath(bar(0), paint);
    canvas.drawPath(bar(barWidth + gap), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
