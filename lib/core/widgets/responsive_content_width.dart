import 'package:flutter/material.dart';

/// Centers child content and applies breakpoint-based max width for dashboard layouts.
class ResponsiveContentWidth extends StatelessWidget {
  const ResponsiveContentWidth({
    super.key,
    required this.child,
    this.padding,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;

  /// Mobile ~90%, tablet ~70%, desktop/web max 900px (clamped 800–1000).
  static double maxWidthFor(double parentMaxWidth) {
    if (parentMaxWidth >= 1024) {
      return 900.0.clamp(800.0, 1000.0);
    }
    if (parentMaxWidth >= 600) {
      return parentMaxWidth * 0.70;
    }
    return parentMaxWidth * 0.90;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = maxWidthFor(constraints.maxWidth);

        return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: width),
            child: Padding(
              padding: padding ?? const EdgeInsets.symmetric(horizontal: 16),
              child: child,
            ),
          ),
        );
      },
    );
  }
}
