import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// "By continuing you are agreeing with" on one line, then the linked
/// "Terms Of Use and Privacy Policy" line.
///
/// The links are visual only for now: [onTermsTap] / [onPrivacyTap] are no-ops
/// until the legal pages exist.
class TermsFooter extends StatelessWidget {
  /// Poppins 14/24 styles shared by the mobile number and verification screens.
  static final TextStyle defaultPrefixStyle = AppTypography.terms14.copyWith(
    fontFamily: AppTypography.poppins,
  );
  static final TextStyle defaultLinkStyle = AppTypography.termsLink14.copyWith(
    fontFamily: AppTypography.poppins,
    fontWeight: FontWeight.w700,
    color: AppColors.black,
  );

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
      label: '${prefix.trimRight()} $termsLabel$middle$privacyLabel',
      excludeSemantics: true,
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: prefix,
              style: prefixStyle ?? defaultPrefixStyle,
            ),
            TextSpan(
              text: termsLabel,
              style: linkStyle ?? defaultLinkStyle,
              recognizer: TapGestureRecognizer()..onTap = onTermsTap,
            ),
            TextSpan(
              text: middle,
              style: prefixStyle ?? defaultPrefixStyle,
            ),
            TextSpan(
              text: privacyLabel,
              style: linkStyle ?? defaultLinkStyle,
              recognizer: TapGestureRecognizer()..onTap = onPrivacyTap,
            ),
          ],
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}
