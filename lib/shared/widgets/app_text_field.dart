import 'package:material_ui/material_ui.dart';

import 'package:boarding_house_finder/core/theme/app_colors.dart';
import 'package:boarding_house_finder/core/theme/app_spacing.dart';
import 'package:boarding_house_finder/core/theme/app_typography.dart';

/// Accessible StayFinder text input with optional password visibility toggle.
class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    required this.label,
    this.hintText,
    this.controller,
    this.validator,
    this.keyboardType,
    this.textInputAction,
    this.obscureText = false,
    this.enabled = true,
    this.prefixIcon,
    this.maxLines = 1,
    this.onChanged,
    this.onFieldSubmitted,
  });

  final String label;
  final String? hintText;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final bool obscureText;
  final bool enabled;
  final IconData? prefixIcon;
  final int maxLines;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onFieldSubmitted;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late bool _obscured;

  @override
  void initState() {
    super.initState();
    _obscured = widget.obscureText;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          widget.label,
          style: AppTypography.captionMedium.copyWith(
            color: widget.enabled ? AppColors.mainText : AppColors.disabledText,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        TextFormField(
          controller: widget.controller,
          validator: widget.validator,
          keyboardType: widget.keyboardType,
          textInputAction: widget.textInputAction,
          obscureText: widget.obscureText ? _obscured : false,
          enabled: widget.enabled,
          maxLines: widget.obscureText ? 1 : widget.maxLines,
          onChanged: widget.onChanged,
          onFieldSubmitted: widget.onFieldSubmitted,
          style: AppTypography.body.copyWith(
            color: widget.enabled ? AppColors.mainText : AppColors.disabledText,
          ),
          decoration: InputDecoration(
            hintText: widget.hintText,
            fillColor: widget.enabled
                ? AppColors.surfaceWhite
                : AppColors.subtleSurface,
            prefixIcon: widget.prefixIcon != null
                ? Icon(
                    widget.prefixIcon,
                    size: AppSpacing.iconMd,
                    color: widget.enabled
                        ? AppColors.secondaryText
                        : AppColors.disabledText,
                  )
                : null,
            suffixIcon: widget.obscureText
                ? IconButton(
                    tooltip: _obscured ? 'Show password' : 'Hide password',
                    onPressed: widget.enabled
                        ? () => setState(() => _obscured = !_obscured)
                        : null,
                    icon: Icon(
                      _obscured
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      size: AppSpacing.iconMd,
                      color: AppColors.secondaryText,
                    ),
                  )
                : null,
          ),
        ),
      ],
    );
  }
}
