import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/router/onboarding_navigation.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/lavender_button.dart';
import '../../../../core/widgets/onboarding_progress_bar.dart';
import '../../../../core/widgets/onboarding_scaffold.dart';
import '../../../../core/widgets/otp_box_row.dart';
import '../../../../core/widgets/terms_footer.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../application/onboarding_notifier.dart';
import '../../application/onboarding_state.dart';
import '../../domain/onboarding_step.dart';

/// Verification code (step 2/7, Figma `468:4066` filled / `468:4031` empty).
class OtpScreen extends ConsumerStatefulWidget {
  const OtpScreen({super.key});

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  static const int _otpLength = 5;
  static const int _resendSeconds = 40;
  static const Duration _fadeDuration = Duration(milliseconds: 200);

  final TextEditingController _controller = TextEditingController();
  Timer? _autoFetchTimer;
  bool _verifying = false;
  bool _countingDown = false;
  int _secondsRemaining = 0;

  bool get _otpComplete => _controller.text.length == _otpLength;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onOtpChanged);
    if (!ref.read(onboardingProvider).otpAutoFetchShown) {
      _startCountdown(notify: false, markShown: false);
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

  void _startCountdown({bool notify = true, bool markShown = true}) {
    if (markShown) {
      ref.read(onboardingProvider.notifier).markOtpAutoFetchShown();
    }
    _autoFetchTimer?.cancel();
    if (notify && mounted) {
      setState(() {
        _secondsRemaining = _resendSeconds;
        _countingDown = true;
      });
    } else {
      _secondsRemaining = _resendSeconds;
      _countingDown = true;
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
          _countingDown = false;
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

  void _editNumber() {
    if (Navigator.of(context).canPop()) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final OnboardingState state = ref.watch(onboardingProvider);
    final String phoneNumber =
        '${state.countryDialCode} ${state.phoneNumber}'.trim();

    return OnboardingPopScope(
      isBusy: _verifying,
      child: OnboardingScaffold(
        header: OnboardingProgressBar(
          step: OnboardingSteps.otp,
          totalSteps: OnboardingSteps.total,
          routePath: AppRoutes.otp,
          backSemanticsLabel: l10n.backButtonLabel,
          onBack: _back,
        ),
        body: Column(
          children: [
            const SizedBox(height: 67),
            SizedBox(
              height: 244,
              child: Stack(
                children: [
                  // Figma `security_shield_checkmark 1`.
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: SizedBox(
                        key: const Key('otp-shield-placeholder'),
                        width: 223,
                        height: 223,
                        child: Center(
                          child: SvgPicture.asset(
                            'assets/svgs/36-otp-shield-gradient.svg',
                            width: 140,
                            height: 140,
                            excludeFromSemantics: true,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 183,
                    left: 0,
                    right: 0,
                    child: Text(
                      l10n.otpTitle,
                      textAlign: TextAlign.center,
                      style: AppTypography.heading24.copyWith(
                        height: 36 / 24,
                        fontFamily: AppTypography.poppins,
                      ),
                    ),
                  ),
                  Positioned(
                    top: 222,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Semantics(
                        button: true,
                        label: l10n.editPhoneNumber,
                        excludeSemantics: true,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: _editNumber,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: Text(
                                  l10n.otpSubtitle(phoneNumber),
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.subtitle14.copyWith(
                                    fontFamily: AppTypography.poppins,
                                    fontSize: 14,
                                    height: 21 / 14,
                                    color: AppColors.neutral600,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 7),
                              SvgPicture.asset(
                                'assets/svgs/17-edit-pencil.svg',
                                key: const Key('otp-edit-number-icon'),
                                width: 16,
                                height: 17,
                                excludeFromSemantics: true,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 17),
            OtpBoxRow(
              controller: _controller,
              length: _otpLength,
              maxBoxWidth: 45,
              boxHeight: 42,
              gap: 9,
              digitSemanticsLabelBuilder: (int index) =>
                  l10n.otpDigitLabel(index + 1, _otpLength),
            ),
            const SizedBox(height: 40),
            AnimatedSwitcher(
              key: const Key('otp-status-stack'),
              duration: _fadeDuration,
              transitionBuilder: (Widget child, Animation<double> animation) =>
                  FadeTransition(opacity: animation, child: child),
              layoutBuilder:
                  (Widget? currentChild, List<Widget> previousChildren) {
                return Stack(
                  alignment: Alignment.topCenter,
                  children: <Widget>[
                    ...previousChildren,
                    if (currentChild != null) currentChild,
                  ],
                );
              },
              child: _countingDown
                  ? _CountdownRow(
                      key: const ValueKey<String>('countdown'),
                      seconds: _secondsRemaining,
                    )
                  : _ResendRow(
                      key: const ValueKey<String>('resend'),
                      prompt: l10n.resendPrompt,
                      action: l10n.resendAction,
                      onTap: () => _startCountdown(),
                    ),
            ),
          ],
        ),
        bottom: LavenderButton(
          label: l10n.continueLabel,
          height: 48,
          radius: 24,
          onPressed: _otpComplete ? _continue : null,
        ),
        footer: TermsFooter(
          prefix: l10n.termsPrefix,
          termsLabel: l10n.termsOfUse,
          middle: l10n.termsMiddle,
          privacyLabel: l10n.privacyPolicy,
          onTermsTap: () {},
          onPrivacyTap: () {},
        ),
      ),
    );
  }
}

/// `00:40 Sec` countdown (Figma `468:4083`).
String _formatCountdown(int seconds) =>
    '00:${seconds.toString().padLeft(2, '0')} Sec';

class _CountdownRow extends StatelessWidget {
  const _CountdownRow({super.key, required this.seconds});

  final int seconds;

  @override
  Widget build(BuildContext context) {
    final String countdown = _formatCountdown(seconds);
    return Semantics(
      label: countdown,
      child: ExcludeSemantics(
        child: Text(
          countdown,
          style: AppTypography.resend14.copyWith(
            fontFamily: AppTypography.poppins,
            fontSize: 16,
            height: 24 / 16,
            fontWeight: FontWeight.w500,
            color: AppColors.neutral600,
          ),
        ),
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
            style: AppTypography.resend14.copyWith(
              fontFamily: AppTypography.poppins,
            ),
            textAlign: TextAlign.center),
        Semantics(
          button: true,
          label: action,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Text(
                action,
                style: AppTypography.resendLink14.copyWith(
                  fontFamily: AppTypography.poppins,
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
