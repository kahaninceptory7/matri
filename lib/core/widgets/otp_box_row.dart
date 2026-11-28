import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../theme/app_radii.dart';
import '../theme/app_typography.dart';

/// Five OTP boxes (Figma `Frame 427318355`): 48x48, 12 radius, 10 apart.
///
/// A single transparent field owns the input so paste and autofill work; the
/// boxes are painted on top of it. The boxes shrink below 48 when the screen is
/// narrower than the design's 393 and never overflow.
class OtpBoxRow extends StatefulWidget {
  const OtpBoxRow({
    required this.controller,
    required this.digitSemanticsLabelBuilder,
    super.key,
    this.length = 5,
  });

  final TextEditingController controller;
  final int length;
  final String Function(int index) digitSemanticsLabelBuilder;

  @override
  State<OtpBoxRow> createState() => _OtpBoxRowState();
}

class _OtpBoxRowState extends State<OtpBoxRow> {
  static const double _gap = 10;
  static const double _maxBox = 48;

  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onChanged);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onChanged);
    _focusNode.dispose();
    super.dispose();
  }

  void _onChanged() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final String value = widget.controller.text;

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double available =
            constraints.maxWidth - _gap * (widget.length - 1);
        final double box = (available / widget.length).clamp(0.0, _maxBox);

        return Semantics(
          label: widget.digitSemanticsLabelBuilder(0),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _focusNode.requestFocus,
            child: Stack(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (int i = 0; i < widget.length; i++) ...[
                      if (i > 0) const SizedBox(width: _gap),
                      _OtpBox(
                        size: box,
                        digit: i < value.length ? value[i] : '',
                        semanticsLabel: widget.digitSemanticsLabelBuilder(i),
                      ),
                    ],
                  ],
                ),
                Positioned.fill(
                  child: Opacity(
                    opacity: 0,
                    child: TextField(
                      controller: widget.controller,
                      focusNode: _focusNode,
                      autofocus: false,
                      keyboardType: TextInputType.number,
                      maxLength: widget.length,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      decoration: const InputDecoration.collapsed(hintText: ''),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _OtpBox extends StatelessWidget {
  const _OtpBox({
    required this.size,
    required this.digit,
    required this.semanticsLabel,
  });

  final double size;
  final String digit;
  final String semanticsLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticsLabel,
      value: digit.isEmpty ? null : digit,
      child: SizedBox(
        width: size,
        height: _OtpBoxRowState._maxBox,
        child: DecoratedBox(
          decoration: const BoxDecoration(
            color: AppColors.lavender200,
            borderRadius: AppRadii.lgAll,
          ),
          child: Center(child: Text(digit, style: AppTypography.otpDigit)),
        ),
      ),
    );
  }
}
