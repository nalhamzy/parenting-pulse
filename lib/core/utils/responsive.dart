import 'package:flutter/material.dart';

extension ResponsiveContext on BuildContext {
  bool get isTablet => MediaQuery.sizeOf(this).shortestSide >= 600;

  double s(double v) => isTablet ? v * 1.4 : v;

  double get maxContentWidth => isTablet ? 720 : double.infinity;
}

class ResponsiveContentBox extends StatelessWidget {
  final Widget child;
  final double? tabletMaxWidth;

  const ResponsiveContentBox({
    super.key,
    required this.child,
    this.tabletMaxWidth,
  });

  @override
  Widget build(BuildContext context) {
    if (!context.isTablet) return child;
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: tabletMaxWidth ?? 720),
        child: child,
      ),
    );
  }
}
