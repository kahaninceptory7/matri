import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_radii.dart';
import '../theme/app_typography.dart';

/// Figma `BTNS` text variant ("Another Time"): 36 high (6px vertical padding
/// around a 24px line) with a pill radius, full width.
class AppTextButton extends StatelessWidget {
  const AppTextButton({
    required this.label,
    required this.onPressed,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;

  bool get _enabled => onPressed != null;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: _enabled,
      label: label,
      child: SizedBox(
        height: 36,
        width: double.infinity,
        child: Material(
          color: AppColors.white.withAlpha(0),
          borderRadius: AppRadii.pillAll,
          child: InkWell(
            borderRadius: AppRadii.pillAll,
            onTap: onPressed,
            child: Center(
              child: Text(
                label,
                style: AppTypography.button16.copyWith(
                  color: _enabled ? AppColors.brand : AppColors.onDisabled,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
