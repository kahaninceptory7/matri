import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../theme/app_radii.dart';
import '../theme/app_typography.dart';

/// Five OTP boxes (Figma `Frame 427318355`): 48x48, 12 radius, 10 apart.
///
/// A single transparent field owns the input so paste and autofill work; the
/// boxes are painted on top of it. The boxes shrink when the screen is
/// narrower than the design's 393 and never overflow.
class OtpBoxRow extends StatefulWidget {
  const OtpBoxRow({
    required this.controller,
    required this.digitSemanticsLabelBuilder,
    super.key,
    this.length = 5,
    this.maxBoxWidth = 48,
    this.boxHeight = 48,
    this.gap = 10,
  });

  final TextEditingController controller;
  final int length;
  final String Function(int index) digitSemanticsLabelBuilder;
  final double maxBoxWidth;
  final double boxHeight;
  final double gap;

  @override
  State<OtpBoxRow> createState() => _OtpBoxRowState();
}

class _OtpBoxRowState extends State<OtpBoxRow> {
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
            constraints.maxWidth - widget.gap * (widget.length - 1);
        final double box =
            (available / widget.length).clamp(0.0, widget.maxBoxWidth);

        return Semantics(
          label: widget.digitSemanticsLabelBuilder(0),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _focusNode.requestFocus,
            child: SizedBox(
              height: widget.boxHeight,
              child: Stack(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (int i = 0; i < widget.length; i++) ...[
                        if (i > 0) SizedBox(width: widget.gap),
                        _OtpBox(
                          width: box,
                          height: widget.boxHeight,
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
                        decoration:
                            const InputDecoration.collapsed(hintText: ''),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _OtpBox extends StatelessWidget {
  const _OtpBox({
    required this.width,
    required this.height,
    required this.digit,
    required this.semanticsLabel,
  });

  final double width;
  final double height;
  final String digit;
  final String semanticsLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticsLabel,
      value: digit.isEmpty ? null : digit,
      child: SizedBox(
        width: width,
        height: height,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.levelCardSurface,
            borderRadius: AppRadii.lgAll,
            border: Border.all(color: AppColors.optionBorder),
          ),
          child: Center(
            child: ExcludeSemantics(
              child: Text(
                digit.isEmpty ? '-' : digit,
                style: digit.isEmpty
                    ? AppTypography.otpDigit.copyWith(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                        color: AppColors.neutral500,
                      )
                    : AppTypography.otpDigit,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
