import 'package:material_ui/material_ui.dart';

import 'package:boarding_house_finder/core/constants/app_constants.dart';
import 'package:boarding_house_finder/core/theme/app_colors.dart';
import 'package:boarding_house_finder/core/theme/app_spacing.dart';
import 'package:boarding_house_finder/core/theme/app_typography.dart';

/// StayFinder brand mark: simple house icon combined with a location pin.
class StayFinderLogo extends StatelessWidget {
  const StayFinderLogo({
    super.key,
    this.size = 36,
    this.showText = true,
    this.showTagline = false,
    this.stacked = false,
    this.onGreenBackground = true,
  });

  final double size;
  final bool showText;
  final bool showTagline;
  final bool stacked;
  final bool onGreenBackground;

  @override
  Widget build(BuildContext context) {
    final mark = _LogoBadge(
      size: size,
      onGreenBackground: onGreenBackground,
    );

    if (!showText) {
      return Semantics(
        label: '${AppConstants.appName} logo',
        child: mark,
      );
    }

    final titleStyle = (stacked ? AppTypography.heading : AppTypography.subheading)
        .copyWith(
          color: AppColors.mainText,
          fontWeight: FontWeight.w700,
        );

    if (stacked) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          mark,
          const SizedBox(height: AppSpacing.md),
          Text(
            AppConstants.appName,
            style: titleStyle,
            textAlign: TextAlign.center,
          ),
          if (showTagline) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              AppConstants.tagline,
              style: AppTypography.bodySecondary,
              textAlign: TextAlign.center,
            ),
          ],
        ],
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        mark,
        const SizedBox(width: AppSpacing.sm),
        Text(AppConstants.appName, style: titleStyle),
      ],
    );
  }
}

class _LogoBadge extends StatelessWidget {
  const _LogoBadge({
    required this.size,
    required this.onGreenBackground,
  });

  final double size;
  final bool onGreenBackground;

  @override
  Widget build(BuildContext context) {
    final radius = (size * 0.24).clamp(8.0, 20.0);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: onGreenBackground
            ? AppColors.primaryGreen
            : AppColors.primaryGreenSoft,
        borderRadius: BorderRadius.circular(radius),
      ),
      alignment: Alignment.center,
      child: CustomPaint(
        size: Size.square(size * 0.64),
        painter: _HousePinPainter(
          color: onGreenBackground
              ? AppColors.surfaceWhite
              : AppColors.primaryGreen,
          accentColor: onGreenBackground
              ? AppColors.primaryGreen
              : AppColors.surfaceWhite,
        ),
      ),
    );
  }
}

class _HousePinPainter extends CustomPainter {
  const _HousePinPainter({
    required this.color,
    required this.accentColor,
  });

  final Color color;
  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Outer location pin teardrop
    final pinPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final pinPath = Path()
      ..moveTo(w * 0.5, h * 0.96)
      ..cubicTo(w * 0.16, h * 0.64, w * 0.1, h * 0.48, w * 0.1, h * 0.36)
      ..arcToPoint(
        Offset(w * 0.9, h * 0.36),
        radius: Radius.circular(w * 0.4),
        clockwise: true,
      )
      ..cubicTo(w * 0.9, h * 0.48, w * 0.84, h * 0.64, w * 0.5, h * 0.96)
      ..close();

    canvas.drawPath(pinPath, pinPaint);

    // Simple house cut-out inside pin head
    final housePaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final housePath = Path()
      ..moveTo(w * 0.5, h * 0.19)
      ..lineTo(w * 0.72, h * 0.36)
      ..lineTo(w * 0.66, h * 0.36)
      ..lineTo(w * 0.66, h * 0.53)
      ..lineTo(w * 0.55, h * 0.53)
      ..lineTo(w * 0.55, h * 0.43)
      ..lineTo(w * 0.45, h * 0.43)
      ..lineTo(w * 0.45, h * 0.53)
      ..lineTo(w * 0.34, h * 0.53)
      ..lineTo(w * 0.34, h * 0.36)
      ..lineTo(w * 0.28, h * 0.36)
      ..close();

    canvas.drawPath(housePath, housePaint);
  }

  @override
  bool shouldRepaint(covariant _HousePinPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.accentColor != accentColor;
  }
}
