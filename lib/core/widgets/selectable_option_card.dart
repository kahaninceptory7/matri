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
                    ClipOval(
                      child: SizedBox(
                        width: 45,
                        height: 45,
                        child: Transform.scale(
                          // Trims the anti-aliased rim of the exported disc.
                          scale: 1.08,
                          child: Image.asset(
                            iconAsset,
                            fit: BoxFit.cover,
                            filterQuality: FilterQuality.medium,
                            excludeFromSemantics: true,
                          ),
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
