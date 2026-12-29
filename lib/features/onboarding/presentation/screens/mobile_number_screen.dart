import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/router/onboarding_navigation.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/lavender_button.dart';
import '../../../../core/widgets/onboarding_progress_bar.dart';
import '../../../../core/widgets/onboarding_scaffold.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../application/onboarding_notifier.dart';
import '../../application/onboarding_state.dart';
import '../../domain/onboarding_step.dart';

/// Poppins styles measured from Figma frame 82-1669. The family is repeated
/// here so these spans render identically even outside the app theme.
class _MobileNumberStyles {
  static final TextStyle heading = AppTypography.heading24.copyWith(
    fontFamily: AppTypography.poppins,
    color: AppColors.neutral900,
    height: 36 / 24,
  );
  static final TextStyle subtitle = AppTypography.subtitle14.copyWith(
    fontFamily: AppTypography.poppins,
    height: 21 / 14,
  );
  static final TextStyle phone = AppTypography.phoneValue.copyWith(
    fontFamily: AppTypography.poppins,
    fontSize: 16,
    height: 20 / 16,
    color: AppColors.neutral900,
  );
}

/// Screen 3 — "Enter your Mobile Number" (step 1/7, Figma `468:3650`).
class MobileNumberScreen extends ConsumerStatefulWidget {
  const MobileNumberScreen({super.key});

  @override
  ConsumerState<MobileNumberScreen> createState() => _MobileNumberScreenState();
}

class _MobileNumberScreenState extends ConsumerState<MobileNumberScreen> {
  static const int _requiredDigits = 10;

  final TextEditingController _controller = TextEditingController();
  String _dialCode = '+91';

  bool get _phoneComplete => _controller.text.length == _requiredDigits;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onPhoneChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_onPhoneChanged);
    _controller.dispose();
    super.dispose();
  }

  void _onPhoneChanged() {
    if (mounted) setState(() {});
  }

  void _verify() {
    final OnboardingNotifier notifier = ref.read(onboardingProvider.notifier);
    notifier
      ..setPhoneNumber(_controller.text)
      ..setCountryDialCode(_dialCode);
    context.push(AppRoutes.otp);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String countryCode = ref.watch(
      onboardingProvider.select(
        (OnboardingState state) => state.countryCode,
      ),
    );

    return OnboardingPopScope(
      child: OnboardingScaffold(
        header: OnboardingProgressBar(
          step: OnboardingSteps.mobileNumber,
          totalSteps: OnboardingSteps.total,
          routePath: AppRoutes.mobileNumber,
          backSemanticsLabel: l10n.backButtonLabel,
          onBack: () => handleOnboardingBack(context, ref, didPop: false),
        ),
        body: Builder(
          builder: (BuildContext context) {
            final double scale = MediaQuery.sizeOf(context).width / 393;
            double s(double v) => v * scale;

            return Column(
              children: [
                SizedBox(height: s(42)),
                Image.asset(
                  'assets/images/welcome_woman.png',
                  width: s(184),
                  height: s(265),
                  filterQuality: FilterQuality.medium,
                  excludeFromSemantics: true,
                ),
                SizedBox(height: s(17)),
                Text(
                  l10n.mobileTitle,
                  textAlign: TextAlign.center,
                  style: _MobileNumberStyles.heading.copyWith(
                    fontSize: 24 * scale,
                  ),
                ),
                SizedBox(height: s(2)),
                Text(
                  l10n.mobileSubtitle,
                  textAlign: TextAlign.center,
                  style: _MobileNumberStyles.subtitle.copyWith(
                    fontSize: 14 * scale,
                  ),
                ),
                SizedBox(height: s(32)),
                _PhoneNumberField(
                  controller: _controller,
                  semanticsLabel: l10n.mobileNumberLabel,
                  initialCountryCode: countryCode,
                  onCountryChanged:
                      ref.read(onboardingProvider.notifier).setCountryCode,
                  onDialCodeChanged: (String value) => _dialCode = value,
                  pickerTitle: l10n.countryPickerTitle,
                  searchHint: l10n.countryPickerSearchHint,
                  valueStyle: _MobileNumberStyles.phone,
                  maxDigits: _requiredDigits,
                ),
              ],
            );
          },
        ),
        bottom: LavenderButton(
          label: l10n.verify,
          onPressed: _phoneComplete ? _verify : null,
        ),
        footer: _HelpFooter(
          prefix: l10n.havingTrouble,
          action: l10n.getHelp,
        ),
      ),
    );
  }
}

/// Single-line "Having trouble? Get Help" footer with a tappable help link.
class _HelpFooter extends StatelessWidget {
  const _HelpFooter({required this.prefix, required this.action});

  final String prefix;
  final String action;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: prefix,
            style: AppTypography.terms14,
          ),
          TextSpan(
            text: action,
            style: AppTypography.termsLink14,
            semanticsLabel: action,
            recognizer: TapGestureRecognizer()..onTap = () {},
          ),
        ],
      ),
      textAlign: TextAlign.center,
    );
  }
}

/// Outlined `flag + dial code | number` field from Figma `Frame 427318348`.
class _PhoneNumberField extends StatelessWidget {
  const _PhoneNumberField({
    required this.controller,
    required this.semanticsLabel,
    required this.initialCountryCode,
    required this.onCountryChanged,
    required this.onDialCodeChanged,
    required this.pickerTitle,
    required this.searchHint,
    required this.valueStyle,
    required this.maxDigits,
  });

  final TextEditingController controller;
  final String semanticsLabel;
  final String initialCountryCode;
  final ValueChanged<String> onCountryChanged;
  final ValueChanged<String> onDialCodeChanged;
  final String pickerTitle;
  final String searchHint;
  final TextStyle valueStyle;
  final int maxDigits;

  @override
  Widget build(BuildContext context) {
    const OutlineInputBorder outline = OutlineInputBorder(
      borderRadius: AppRadii.fieldAll,
      borderSide: BorderSide(
        color: AppColors.lavender200,
        width: 1,
      ),
    );

    return Semantics(
      textField: true,
      label: semanticsLabel,
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.phone,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(maxDigits),
        ],
        style: valueStyle,
        decoration: InputDecoration(
          contentPadding: const EdgeInsets.only(
            left: AppSpacing.md,
            right: AppSpacing.md,
            top: AppSpacing.xs,
            bottom: AppSpacing.sm,
          ),
          prefixIcon: Padding(
            padding: const EdgeInsets.only(left: AppSpacing.lg),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CountryCodePicker(
                  initialSelection: initialCountryCode,
                  favorite: <String>[initialCountryCode],
                  onChanged: (CountryCode country) {
                    if (country.code != null) {
                      onCountryChanged(country.code!);
                    }
                    if (country.dialCode != null) {
                      onDialCodeChanged(country.dialCode!);
                    }
                  },
                  headerText: pickerTitle,
                  headerTextStyle: AppTypography.subtitle14.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.neutral900,
                  ),
                  topBarPadding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.xxs,
                  ),
                  searchDecoration: InputDecoration(hintText: searchHint),
                  flagWidth: 18,
                  builder: (CountryCode? country) {
                    if (country == null) return const SizedBox.shrink();
                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Image.asset(
                          country.flagUri!,
                          package: 'country_code_picker',
                          width: 18,
                          height: 18,
                          excludeFromSemantics: true,
                        ),
                        const SizedBox(width: 6),
                        Image.asset(
                          'assets/images/ic_chevron_down.png',
                          width: 16,
                          height: 16,
                          excludeFromSemantics: true,
                        ),
                        const SizedBox(width: 12),
                        Text(country.dialCode ?? '', style: valueStyle),
                      ],
                    );
                  },
                ),
                const SizedBox(width: AppSpacing.sm),
                Text('|',
                    style: valueStyle.copyWith(color: AppColors.neutral500)),
                const SizedBox(width: AppSpacing.sm),
              ],
            ),
          ),
          prefixIconConstraints: const BoxConstraints(),
          border: outline,
          enabledBorder: outline,
          focusedBorder: outline.copyWith(
            borderSide: const BorderSide(color: AppColors.brand),
          ),
        ),
      ),
    );
  }
}
