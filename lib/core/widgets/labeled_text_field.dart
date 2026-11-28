import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../theme/app_radii.dart';
import '../theme/app_typography.dart';

/// Label + outlined input used by the About You fields.
///
/// All fields share one skin: 16px label and value, 8px corners, a grey
/// outline at rest, and the primary purple outline while focused.
class LabeledTextField extends StatefulWidget {
  const LabeledTextField({
    required this.label,
    required this.hint,
    required this.semanticsLabel,
    this.controller,
    this.keyboardType,
    this.readOnly = false,
    this.onTap,
    this.suffix,
    this.inputFormatters,
    this.onChanged,
    this.semanticsButton = false,
    super.key,
  });

  final String label;
  final String hint;
  final String semanticsLabel;
  final TextEditingController? controller;
  final TextInputType? keyboardType;
  final bool readOnly;
  final VoidCallback? onTap;
  final Widget? suffix;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;

  /// Set for picker fields (location) so TalkBack announces a button.
  final bool semanticsButton;

  @override
  State<LabeledTextField> createState() => _LabeledTextFieldState();
}

class _LabeledTextFieldState extends State<LabeledTextField> {
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChanged);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChanged);
    _focusNode.dispose();
    super.dispose();
  }

  void _onFocusChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final Color borderColor =
        _focusNode.hasFocus ? AppColors.brand : AppColors.neutral500;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label, style: AppTypography.fieldLabel16),
        const SizedBox(height: 10),
        Semantics(
          button: widget.semanticsButton,
          textField: !widget.semanticsButton,
          label: widget.semanticsLabel,
          child: Container(
            height: 50,
            decoration: BoxDecoration(
              borderRadius: AppRadii.mdAll,
              border: Border.all(color: borderColor),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: widget.controller,
                    focusNode: _focusNode,
                    readOnly: widget.readOnly,
                    onTap: widget.onTap,
                    keyboardType: widget.keyboardType,
                    inputFormatters: widget.inputFormatters,
                    onChanged: widget.onChanged,
                    style: AppTypography.fieldValue16,
                    decoration: InputDecoration.collapsed(
                      hintText: widget.hint,
                      hintStyle: AppTypography.fieldValue16.copyWith(
                        color: AppColors.placeholder,
                      ),
                    ),
                  ),
                ),
                if (widget.suffix != null) ...[
                  const SizedBox(width: 8),
                  widget.suffix!,
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
