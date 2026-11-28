import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../theme/app_typography.dart';

/// "By continuing you are agree with Terms Of Use and Privacy Policy".
///
/// The links are visual only for now: [onTermsTap] / [onPrivacyTap] are no-ops
/// until the legal pages exist.
class TermsFooter extends StatelessWidget {
  const TermsFooter({
    required this.prefix,
    required this.termsLabel,
    required this.middle,
    required this.privacyLabel,
    this.onTermsTap,
    this.onPrivacyTap,
    this.prefixStyle,
    this.linkStyle,
    super.key,
  });

  final String prefix;
  final String termsLabel;
  final String middle;
  final String privacyLabel;
  final VoidCallback? onTermsTap;
  final VoidCallback? onPrivacyTap;
  final TextStyle? prefixStyle;
  final TextStyle? linkStyle;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$prefix $termsLabel $middle $privacyLabel',
      excludeSemantics: true,
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(text: prefix, style: prefixStyle ?? AppTypography.terms14),
            TextSpan(
              text: termsLabel,
              style: linkStyle ?? AppTypography.termsLink14,
              recognizer: TapGestureRecognizer()..onTap = onTermsTap,
            ),
            TextSpan(text: middle, style: prefixStyle ?? AppTypography.terms14),
            TextSpan(
              text: privacyLabel,
              style: linkStyle ?? AppTypography.termsLink14,
              recognizer: TapGestureRecognizer()..onTap = onPrivacyTap,
            ),
          ],
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}
