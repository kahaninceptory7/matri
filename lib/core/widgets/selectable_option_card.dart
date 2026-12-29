import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/app_colors.dart';
import '../theme/app_radii.dart';
import '../theme/app_typography.dart';

/// One multi-select pill card from the question screens (Figma 62 high).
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
        height: 58,
        child: Material(
          color: selected ? AppColors.lavender100 : AppColors.white,
          borderRadius: AppRadii.optionCardAll,
          child: InkWell(
            borderRadius: AppRadii.optionCardAll,
            onTap: onTap,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: AppRadii.optionCardAll,
                border: Border.all(
                  color: AppColors.optionBorder,
                  width: 1,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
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
                        child: iconAsset.isEmpty
                            ? const SizedBox(
                                key: Key('option-avatar-icon'),
                                width: 24,
                                height: 24,
                              )
                            : iconAsset.endsWith('.svg')
                                ? SvgPicture.asset(
                                    iconAsset,
                                    key: const Key('option-avatar-icon'),
                                    width: 32,
                                    height: 32,
                                    excludeFromSemantics: true,
                                  )
                                : Image.asset(
                                    iconAsset,
                                    key: const Key('option-avatar-icon'),
                                    width: 47,
                                    height: 47,
                                    fit: BoxFit.contain,
                                    filterQuality: FilterQuality.medium,
                                    excludeFromSemantics: true,
                                  ),
                      ),
                    ),
                    const SizedBox(width: 12),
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
