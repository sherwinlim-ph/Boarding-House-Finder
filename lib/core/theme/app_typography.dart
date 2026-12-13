import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import 'package:boarding_house_finder/core/theme/app_colors.dart';

/// StayFinder typography scale (Poppins only, weights 400/500/600/700).
abstract final class AppTypography {
  static TextStyle _poppins({
    required double fontSize,
    required FontWeight fontWeight,
    required double height,
    Color color = AppColors.mainText,
  }) {
    return GoogleFonts.poppins(
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: height,
      letterSpacing: 0,
      color: color,
    );
  }

  static final TextStyle display = _poppins(
    fontSize: 32,
    fontWeight: FontWeight.w700,
    height: 1.25,
  );

  static final TextStyle heading = _poppins(
    fontSize: 24,
    fontWeight: FontWeight.w600,
    height: 1.3,
  );

  static final TextStyle subheading = _poppins(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    height: 1.35,
  );

  static final TextStyle body = _poppins(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.5,
  );

  static final TextStyle bodyMedium = _poppins(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    height: 1.5,
  );

  static final TextStyle bodySecondary = _poppins(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.5,
    color: AppColors.secondaryText,
  );

  static final TextStyle caption = _poppins(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    height: 1.4,
    color: AppColors.secondaryText,
  );

  static final TextStyle captionMedium = _poppins(
    fontSize: 13,
    fontWeight: FontWeight.w500,
    height: 1.4,
    color: AppColors.mainText,
  );

  static final TextStyle buttonLabel = _poppins(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 1.25,
    color: AppColors.surfaceWhite,
  );

  static final TextTheme textTheme = TextTheme(
    displayLarge: display,
    headlineMedium: heading,
    titleLarge: subheading,
    titleMedium: bodyMedium,
    bodyLarge: body,
    bodyMedium: body,
    bodySmall: caption,
    labelLarge: buttonLabel,
    labelMedium: captionMedium,
  );
}
