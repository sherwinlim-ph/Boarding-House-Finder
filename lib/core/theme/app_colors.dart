import 'package:material_ui/material_ui.dart';

/// Approved StayFinder color palette (Light Mode only).
/// Do not introduce colors outside this palette.
abstract final class AppColors {
  // Brand & Primary
  static const Color primaryGreen = Color(0xFF2E7D5B);
  static const Color secondaryGreen = Color(0xFFA8D5BA);
  static const Color accentYellow = Color(0xFFF4C95D);

  // Surfaces & Backgrounds
  static const Color background = Color(0xFFF8FAF9);
  static const Color surfaceWhite = Color(0xFFFFFFFF);
  static const Color subtleSurface = Color(0xFFF0F2F1);

  // Typography
  static const Color mainText = Color(0xFF222222);
  static const Color secondaryText = Color(0xFF737373);
  static const Color disabledText = Color(0xFFBDBDBD);

  // Borders & Dividers
  static const Color border = Color(0xFFE0E5E2);
  static const Color divider = Color(0xFFEAEEEC);

  // Status
  static const Color success = Color(0xFF2E7D32);
  static const Color warning = Color(0xFFF9A825);
  static const Color error = Color(0xFFD32F2F);
  static const Color info = Color(0xFF1976D2);

  // Map Pins
  static const Color mapPinDefault = primaryGreen;
  static const Color mapPinSelected = Color(0xFFF57C00);
  static const Color mapPinSaved = error;

  // Soft tints derived from approved palette for chips/badges
  static const Color primaryGreenSoft = Color(0x1A2E7D5B);
  static const Color accentYellowSoft = Color(0x33F4C95D);
  static const Color errorSoft = Color(0x1AD32F2F);
  static const Color successSoft = Color(0x1A2E7D32);
  static const Color warningSoft = Color(0x1AF9A825);
  static const Color shadow = Color(0x14222222);
}
