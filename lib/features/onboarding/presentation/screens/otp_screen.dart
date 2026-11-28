import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/router/onboarding_navigation.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/onboarding_scaffold.dart';
import '../../../../core/widgets/otp_box_row.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/progress_header.dart';
import '../../../../core/widgets/terms_footer.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../application/onboarding_notifier.dart';
import '../../application/onboarding_state.dart';
import '../../domain/onboarding_step.dart';
import '../widgets/intro_logo.dart';

/// Screen 4 — "Enter OTP Verification" (step 3/8).
///
/// The Figma file contains both the empty and the filled state of this frame;
/// one screen covers both.
class OtpScreen extends ConsumerStatefulWidget {
  const OtpScreen({super.key});

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  static const int _otpLength = 5;
  static const int _autoFetchSeconds = 30;
  static const Duration _fadeDuration = Duration(milliseconds: 200);

  final TextEditingController _controller = TextEditingController();
  Timer? _autoFetchTimer;
  bool _verifying = false;
  bool _autoFetching = false;
  int _secondsRemaining = 0;

  bool get _otpComplete => _controller.text.length == _otpLength;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onOtpChanged);
    if (!ref.read(onboardingProvider).otpAutoFetchShown) {
      _startAutoFetch(notify: false, markShown: false);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          ref.read(onboardingProvider.notifier).markOtpAutoFetchShown();
        }
      });
    }
  }

  @override
  void dispose() {
    _autoFetchTimer?.cancel();
    _controller.removeListener(_onOtpChanged);
    _controller.dispose();
    super.dispose();
  }

  void _onOtpChanged() {
    if (mounted) setState(() {});
  }

  void _startAutoFetch({bool notify = true, bool markShown = true}) {
    if (markShown) {
      ref.read(onboardingProvider.notifier).markOtpAutoFetchShown();
    }
    _autoFetchTimer?.cancel();
    if (notify && mounted) {
      setState(() {
        _secondsRemaining = _autoFetchSeconds;
        _autoFetching = true;
      });
    } else {
      _secondsRemaining = _autoFetchSeconds;
      _autoFetching = true;
    }
    _autoFetchTimer = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      final int remaining = _secondsRemaining - 1;
      if (remaining <= 0) {
        timer.cancel();
        setState(() {
          _secondsRemaining = 0;
          _autoFetching = false;
        });
        return;
      }
      setState(() => _secondsRemaining = remaining);
    });
  }

  Future<void> _continue() async {
    if (_verifying || !_otpComplete) return;
    setState(() => _verifying = true);
    // Stub auth: no API, no storage — just a short pause.
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    setState(() => _verifying = false);
    // Keep the flow on the stack so back returns to verification.
    context.push(AppRoutes.aboutYou);
  }

  void _back() {
    _controller.clear();
    handleOnboardingBack(context, ref, didPop: false, isBusy: _verifying);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String phoneNumber = ref.watch(
      onboardingProvider.select((OnboardingState state) => state.phoneNumber),
    );
    final String maskedNumber = _maskPhoneNumber(phoneNumber);

    return OnboardingPopScope(
      isBusy: _verifying,
      child: OnboardingScaffold(
        header: ProgressHeader(
          step: OnboardingSteps.otp,
          totalSteps: OnboardingSteps.total,
          routePath: AppRoutes.otp,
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
              l10n.otpSubtitle(maskedNumber),
              textAlign: TextAlign.center,
              style: AppTypography.subtitle14,
            ),
            const SizedBox(height: AppSpacing.xl5),
            OtpBoxRow(
              controller: _controller,
              length: _otpLength,
              digitSemanticsLabelBuilder: (int index) =>
                  l10n.otpDigitLabel(index + 1, _otpLength),
            ),
            const SizedBox(height: AppSpacing.xxl),
            AnimatedSwitcher(
              key: const Key('otp-status-stack'),
              duration: _fadeDuration,
              transitionBuilder: (Widget child, Animation<double> animation) =>
                  FadeTransition(opacity: animation, child: child),
              layoutBuilder:
                  (Widget? currentChild, List<Widget> previousChildren) {
                return Stack(
                  alignment: Alignment.center,
                  children: <Widget>[
                    ...previousChildren,
                    if (currentChild != null) currentChild,
                  ],
                );
              },
              child: _autoFetching
                  ? _AutoFetchRow(
                      key: const ValueKey<String>('auto-fetch'),
                      label: l10n.autoFetchingOtp,
                      seconds: _secondsRemaining,
                    )
                  : _ResendRow(
                      key: const ValueKey<String>('resend'),
                      prompt: l10n.resendPrompt,
                      action: l10n.resendAction,
                      onTap: () => _startAutoFetch(),
                    ),
            ),
          ],
        ),
        bottom: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            PrimaryButton(
              label: l10n.continueLabel,
              onPressed: _otpComplete ? _continue : null,
            ),
            const SizedBox(height: AppSpacing.xl5),
            TermsFooter(
              prefix: l10n.termsPrefix,
              termsLabel: l10n.termsOfUse,
              middle: l10n.termsMiddle,
              privacyLabel: l10n.privacyPolicy,
              onTermsTap: () {},
              onPrivacyTap: () {},
            ),
          ],
        ),
      ),
    );
  }
}

/// Hides every digit except the last three (e.g. `9876543210` → `*******210`).
String _maskPhoneNumber(String phoneNumber) {
  final String digits = phoneNumber.replaceAll(RegExp(r'\D'), '');
  if (digits.length <= 3) return digits;
  return '${'*' * (digits.length - 3)}${digits.substring(digits.length - 3)}';
}

/// `mm:ss` countdown shown while the OTP is being auto-fetched.
String _formatCountdown(int seconds) =>
    '00:${seconds.toString().padLeft(2, '0')}';

class _AutoFetchRow extends StatelessWidget {
  const _AutoFetchRow({
    super.key,
    required this.label,
    required this.seconds,
  });

  final String label;
  final int seconds;

  @override
  Widget build(BuildContext context) {
    final String countdown = _formatCountdown(seconds);
    return Semantics(
      label: '$label $countdown',
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          ExcludeSemantics(
            child: Text(
              countdown,
              style: AppTypography.resend14.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.brand,
              ),
            ),
          ),
          const SizedBox(width: 8),
          ExcludeSemantics(
            child: Text(label, style: AppTypography.resend14),
          ),
        ],
      ),
    );
  }
}

class _ResendRow extends StatelessWidget {
  const _ResendRow({
    super.key,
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
              child: Text(
                action,
                style: AppTypography.resendLink14.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
