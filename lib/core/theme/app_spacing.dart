import 'package:material_ui/material_ui.dart';

/// StayFinder spacing, radius, icon size, accessibility, and motion tokens.
abstract final class AppSpacing {
  // 8px base spacing scale
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 40;

  // Screen padding
  static const double mobilePadding = 16;
  static const double desktopPadding = 24;

  // Breakpoints
  static const double tabletBreakpoint = 720;
  static const double desktopBreakpoint = 1024;

  // Corner radii
  static const double buttonRadius = 8;
  static const double inputRadius = 8;
  static const double cardRadius = 12;
  static const double bottomSheetRadius = 16;

  // Icon sizes
  static const double iconSm = 16;
  static const double iconMd = 20;
  static const double iconLg = 24;

  // Accessibility
  static const double minTapTarget = 44;

  // Subtle elevation
  static const List<BoxShadow> cardShadow = [
    BoxShadow(
      color: Color(0x0F222222),
      blurRadius: 12,
      offset: Offset(0, 3),
    ),
  ];

  static const List<BoxShadow> floatingShadow = [
    BoxShadow(
      color: Color(0x16222222),
      blurRadius: 16,
      offset: Offset(0, 6),
    ),
  ];

  // Motion durations (200-300ms)
  static const Duration motionFast = Duration(milliseconds: 200);
  static const Duration motionNormal = Duration(milliseconds: 250);
  static const Duration motionSlow = Duration(milliseconds: 300);

  static EdgeInsets screenPadding(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final horizontal = width >= desktopBreakpoint
        ? desktopPadding
        : mobilePadding;
    return EdgeInsets.symmetric(horizontal: horizontal);
  }
}
