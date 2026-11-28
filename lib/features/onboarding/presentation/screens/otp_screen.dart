import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/router/onboarding_navigation.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/onboarding_scaffold.dart';
import '../../../../core/widgets/otp_box_row.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/progress_header.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/onboarding_step.dart';
import '../widgets/intro_logo.dart';

/// Screen 4 — "Enter OTP Verification" (step 3/8).
///
/// The Figma file contains both the empty and the filled state of this frame;
/// one screen covers both.
class OtpScreen extends ConsumerStatefulWidget {
  const OtpScreen({super.key, this.maskedNumber = '******789'});

  final String maskedNumber;

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  final TextEditingController _controller = TextEditingController();
  bool _verifying = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    if (_verifying) return;
    setState(() => _verifying = true);
    // Stub auth: no API, no storage — just a short pause.
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    setState(() => _verifying = false);
    // Replaces the whole stack: the auth screens are gone for good.
    context.go(AppRoutes.aboutYou);
  }

  void _back() {
    _controller.clear();
    handleOnboardingBack(context, ref, didPop: false, isBusy: _verifying);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    return OnboardingPopScope(
      isBusy: _verifying,
      child: OnboardingScaffold(
        header: ProgressHeader(
          step: OnboardingSteps.otp,
          totalSteps: OnboardingSteps.total,
          backSemanticsLabel: l10n.backButtonLabel,
          onBack: _back,
        ),
        body: Column(
          children: [
            const SizedBox(height: AppSpacing.xxl),
            const IntroLogo(height: 50),
            const SizedBox(height: AppSpacing.xl5),
            Image.asset(
              'assets/images/otp_phone.png',
              width: 224,
              height: 190,
              filterQuality: FilterQuality.medium,
              excludeFromSemantics: true,
            ),
            const SizedBox(height: AppSpacing.xxl),
            Text(
              l10n.otpTitle,
              textAlign: TextAlign.center,
              style: AppTypography.heading24,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.otpSubtitle(widget.maskedNumber),
              textAlign: TextAlign.center,
              style: AppTypography.subtitle14,
            ),
            const SizedBox(height: AppSpacing.xl5),
            OtpBoxRow(
              controller: _controller,
              digitSemanticsLabelBuilder: (int index) =>
                  l10n.otpDigitLabel(index + 1, 5),
            ),
            const SizedBox(height: AppSpacing.xxl),
            _ResendRow(
              prompt: l10n.resendPrompt,
              action: l10n.resendAction,
              onTap: () {},
            ),
          ],
        ),
        bottom: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            PrimaryButton(
              label: l10n.continueLabel,
              onPressed: _continue,
            ),
            const SizedBox(height: AppSpacing.xl5),
            _TermsLine(l10n: l10n),
          ],
        ),
      ),
    );
  }
}

class _ResendRow extends StatelessWidget {
  const _ResendRow({
    required this.prompt,
    required this.action,
    required this.onTap,
  });

  final String prompt;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(prompt,
            style: AppTypography.resend14, textAlign: TextAlign.center),
        Semantics(
          button: true,
          label: action,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(action, style: AppTypography.resendLink14),
            ),
          ),
        ),
      ],
    );
  }
}

class _TermsLine extends StatelessWidget {
  const _TermsLine({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '${l10n.termsPrefix}${l10n.termsOfUse}'
          '${l10n.termsMiddle}${l10n.privacyPolicy}',
      excludeSemantics: true,
      child: Text(
        '${l10n.termsPrefix}${l10n.termsOfUse}'
        '${l10n.termsMiddle}${l10n.privacyPolicy}',
        textAlign: TextAlign.center,
        style: AppTypography.terms14,
      ),
    );
  }
}
