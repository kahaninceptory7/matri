import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_radii.dart';
import '../theme/app_typography.dart';

/// One multi-select card from the question screens (Figma 62 high, 12 radius).
///
/// The Figma frames only show the unselected state; selection reuses the
/// brand purple so the choice is visible and accessible.
class SelectableOptionCard extends StatelessWidget {
  const SelectableOptionCard({
    required this.label,
    required this.iconAsset,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final String label;
  final String iconAsset;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: SizedBox(
        height: 62,
        child: Material(
          color: selected ? AppColors.lavender100 : AppColors.white,
          borderRadius: AppRadii.lgAll,
          child: InkWell(
            borderRadius: AppRadii.lgAll,
            onTap: onTap,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: AppRadii.lgAll,
                border: Border.all(
                  color: selected ? AppColors.brand : AppColors.optionBorder,
                  width: selected ? 1.5 : 1,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    // Figma draws the lavender disc and the icon as separate
                    // layers. Keep the disc circular and centre the icon-only
                    // asset inside it so every option aligns, regardless of
                    // the artwork's own padding.
                    Container(
                      key: const Key('option-avatar'),
                      width: 47,
                      height: 47,
                      clipBehavior: Clip.antiAlias,
                      decoration: const BoxDecoration(
                        color: AppColors.lavenderSurface,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Image.asset(
                          iconAsset,
                          key: const Key('option-avatar-icon'),
                          width: 45,
                          height: 45,
                          fit: BoxFit.contain,
                          filterQuality: FilterQuality.medium,
                          excludeFromSemantics: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Text(
                        label,
                        style: AppTypography.optionLabel,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
