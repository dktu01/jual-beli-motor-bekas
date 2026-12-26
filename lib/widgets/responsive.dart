import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';

/// Kelas ukuran jendela (mengikuti Material 3 window size classes).
enum WindowClass { compact, medium, expanded, large }

abstract final class AppBreakpoints {
  static const double medium = 600;
  static const double expanded = 840;
  static const double large = 1200;
}

extension ResponsiveContext on BuildContext {
  double get windowWidth => MediaQuery.sizeOf(this).width;

  WindowClass get windowClass {
    final width = windowWidth;
    if (width >= AppBreakpoints.large) return WindowClass.large;
    if (width >= AppBreakpoints.expanded) return WindowClass.expanded;
    if (width >= AppBreakpoints.medium) return WindowClass.medium;
    return WindowClass.compact;
  }

  bool get isCompact => windowWidth < AppBreakpoints.medium;
  bool get isTablet => windowWidth >= AppBreakpoints.medium;
  bool get isExpanded => windowWidth >= AppBreakpoints.expanded;

  /// Padding horizontal layar sesuai ukuran jendela.
  double get pagePadding {
    final width = windowWidth;
    if (width >= AppBreakpoints.expanded) return AppSpacing.screenExpanded;
    if (width >= AppBreakpoints.medium) return AppSpacing.screenMedium;
    return AppSpacing.screenCompact;
  }

  /// Ambil nilai berbeda per kelas jendela.
  T responsive<T>({
    required T compact,
    T? medium,
    T? expanded,
    T? large,
  }) {
    switch (windowClass) {
      case WindowClass.compact:
        return compact;
      case WindowClass.medium:
        return medium ?? compact;
      case WindowClass.expanded:
        return expanded ?? medium ?? compact;
      case WindowClass.large:
        return large ?? expanded ?? medium ?? compact;
    }
  }
}

/// Jumlah kolom grid berdasarkan lebar tersedia dan lebar minimum item.
int gridColumnsFor(double width, {double minItemWidth = 320, int max = 4}) {
  final count = (width / minItemWidth).floor();
  return count.clamp(1, max);
}

/// Membatasi lebar konten di layar lebar dan menengahkan.
class ContentConstraint extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry? padding;

  const ContentConstraint({
    super.key,
    required this.child,
    this.maxWidth = AppSpacing.maxContentWidth,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final content = ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: child,
    );
    return Align(
      alignment: Alignment.topCenter,
      child: padding == null ? content : Padding(padding: padding!, child: content),
    );
  }
}
