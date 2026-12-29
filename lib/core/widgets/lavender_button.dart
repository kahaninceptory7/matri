import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// Soft lavender pill from the Welcome "Let’s Get Started" button.
///
/// Used for primary actions that follow the welcome treatment rather than the
/// solid-purple [PrimaryButton]; the disabled state reuses its grey gradient.
class LavenderButton extends StatelessWidget {
  const LavenderButton({
    required this.label,
    required this.onPressed,
    this.height = 48,
    this.radius = 30,
    this.color,
    this.fontWeight,
    this.textColor,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final double height;
  final double radius;

  /// Optional enabled-surface override; defaults to translucent `lavender200`.
  final Color? color;
  final FontWeight? fontWeight;
  final Color? textColor;

  bool get _enabled => onPressed != null;

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = BorderRadius.all(Radius.circular(this.radius));
    return Semantics(
      button: true,
      enabled: _enabled,
      label: label,
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radius,
            color: _enabled
                ? (color ?? AppColors.lavender200.withAlpha(0xB8))
                : null,
            gradient: _enabled
                ? null
                : const LinearGradient(
                    colors: [AppColors.disabledStart, AppColors.disabledEnd],
                  ),
          ),
          child: Material(
            color: AppColors.transparent,
            borderRadius: radius,
            child: InkWell(
              borderRadius: radius,
              onTap: onPressed,
              child: Center(
                child: Text(
                  label,
                  style: AppTypography.button16.copyWith(
                    fontSize: 16,
                    height: 32 / 16,
                    fontWeight: fontWeight ?? FontWeight.w600,
                    color: _enabled
                        ? (textColor ?? AppColors.neutral950)
                        : AppColors.onDisabled,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
