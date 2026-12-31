import 'package:material_ui/material_ui.dart';

/// Breakpoint helpers and centered max-width container so PickupSafe
/// scales cleanly across Android phones, iOS phones, and tablets.
abstract final class ResponsiveLayout {
  static const double tabletBreakpoint = 600;
  static const double desktopBreakpoint = 1024;
  static const double maxContentWidth = 840;

  static bool isTablet(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= tabletBreakpoint;

  static bool isDesktop(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= desktopBreakpoint;

  /// Wraps screen content in a centered max-width box on tablets/desktops
  /// while keeping full edge-to-edge layout on mobile phones.
  static Widget constrain(Widget child) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth <= maxContentWidth) {
          return child;
        }
        return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: maxContentWidth),
            child: child,
          ),
        );
      },
    );
  }
}
