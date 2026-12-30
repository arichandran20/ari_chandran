import 'package:material_ui/material_ui.dart';

import '../constants/app_constants.dart';

enum ScreenSize { compact, medium, expanded }

abstract final class Responsive {
  static ScreenSize sizeOf(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= AppConstants.expandedBreakpoint) {
      return ScreenSize.expanded;
    }
    if (width >= AppConstants.compactBreakpoint) {
      return ScreenSize.medium;
    }
    return ScreenSize.compact;
  }

  static bool isCompact(BuildContext context) =>
      sizeOf(context) == ScreenSize.compact;

  static bool isExpanded(BuildContext context) =>
      sizeOf(context) == ScreenSize.expanded;

  static int gridColumns(BuildContext context, {int max = 3}) {
    return switch (sizeOf(context)) {
      ScreenSize.compact => 1,
      ScreenSize.medium => 2,
      ScreenSize.expanded => max,
    };
  }

  static EdgeInsets pagePadding(BuildContext context) {
    return switch (sizeOf(context)) {
      ScreenSize.compact => const EdgeInsets.fromLTRB(16, 12, 16, 24),
      ScreenSize.medium => const EdgeInsets.fromLTRB(24, 18, 24, 28),
      ScreenSize.expanded => const EdgeInsets.fromLTRB(32, 24, 32, 32),
    };
  }
}

class ResponsiveContainer extends StatelessWidget {
  const ResponsiveContainer({
    super.key,
    required this.child,
    this.maxWidth = AppConstants.maxContentWidth,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}
