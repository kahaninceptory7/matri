import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_radii.dart';
import '../theme/app_typography.dart';

/// Figma `BTNS` component: 48 high, 12 radius, brand fill.
///
/// The disabled state uses the grey gradient from the question screens.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    required this.label,
    required this.onPressed,
    this.semanticsLabel,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final String? semanticsLabel;

  bool get _enabled => onPressed != null;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: _enabled,
      label: semanticsLabel ?? label,
      child: SizedBox(
        height: 48,
        width: double.infinity,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: AppRadii.lgAll,
            color: _enabled ? AppColors.brand : null,
            gradient: _enabled
                ? null
                : const LinearGradient(
                    colors: [AppColors.disabledStart, AppColors.disabledEnd],
                  ),
          ),
          child: Material(
            color: AppColors.white.withAlpha(0),
            borderRadius: AppRadii.lgAll,
            child: InkWell(
              borderRadius: AppRadii.lgAll,
              onTap: onPressed,
              child: Center(
                child: Text(
                  label,
                  style: AppTypography.button16.copyWith(
                    color: _enabled ? AppColors.onBrand : AppColors.onDisabled,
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
