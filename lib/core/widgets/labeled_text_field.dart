import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../theme/app_radii.dart';
import '../theme/app_typography.dart';

/// Label + outlined input, matching the About You fields.
///
/// Figma uses two field skins: radius 5 with a black border (email, city) and
/// radius 8 with a lavender border (full name, date of birth).
class LabeledTextField extends StatelessWidget {
  const LabeledTextField({
    required this.label,
    required this.hint,
    required this.semanticsLabel,
    this.controller,
    this.accented = false,
    this.dense = false,
    this.keyboardType,
    this.readOnly = false,
    this.onTap,
    this.suffix,
    this.inputFormatters,
    this.onChanged,
    super.key,
  });

  final String label;
  final String hint;
  final String semanticsLabel;
  final TextEditingController? controller;

  /// `true` for the full name / date of birth styling.
  final bool accented;

  /// `true` for the shorter email label and field.
  final bool dense;

  final TextInputType? keyboardType;
  final bool readOnly;
  final VoidCallback? onTap;
  final Widget? suffix;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = accented ? AppRadii.mdAll : AppRadii.smAll;
    final Color border =
        accented ? AppColors.fieldOutlineAccent : AppColors.black;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: dense ? AppTypography.fieldLabel16 : AppTypography.fieldLabel20,
        ),
        const SizedBox(height: 10),
        Semantics(
          textField: true,
          label: semanticsLabel,
          child: Container(
            height: dense ? 50 : 48,
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(color: border),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    readOnly: readOnly,
                    onTap: onTap,
                    keyboardType: keyboardType,
                    inputFormatters: inputFormatters,
                    onChanged: onChanged,
                    style: dense
                        ? AppTypography.fieldValue16
                        : AppTypography.fieldValue20,
                    decoration: InputDecoration.collapsed(
                      hintText: hint,
                      hintStyle: (dense
                              ? AppTypography.fieldValue16
                              : AppTypography.fieldValue20)
                          .copyWith(color: AppColors.placeholder),
                    ),
                  ),
                ),
                if (suffix != null) ...[
                  const SizedBox(width: 8),
                  suffix!,
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
