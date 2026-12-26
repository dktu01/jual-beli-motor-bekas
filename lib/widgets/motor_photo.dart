import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';

/// Foto unit motor. Bila file tidak ada / gagal dimuat, tampil placeholder
/// bergradasi dengan ikon motor — bukan error merah.
class MotorPhoto extends StatelessWidget {
  final String? path;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius borderRadius;
  final double iconSize;

  const MotorPhoto({
    super.key,
    this.path,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius = AppRadius.smAll,
    this.iconSize = 36,
  });

  @override
  Widget build(BuildContext context) {
    final file = path;
    final Widget image;
    if (file == null || file.isEmpty) {
      image = _placeholder();
    } else {
      image = Image.file(
        File(file),
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (context, error, stackTrace) => _placeholder(),
      );
    }
    return ClipRRect(
      borderRadius: borderRadius,
      child: SizedBox(width: width, height: height, child: image),
    );
  }

  Widget _placeholder() {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.surfaceHigh, AppColors.surface],
        ),
      ),
      child: Center(
        child: Icon(Icons.two_wheeler_outlined, color: AppColors.outlineStrong),
      ),
    );
  }
}
