import 'package:country_code_picker/country_code_picker.dart';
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
import '../../../../core/widgets/onboarding_scaffold.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/progress_header.dart';
import '../../../../core/widgets/terms_footer.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../application/onboarding_notifier.dart';
import '../../application/onboarding_state.dart';
import '../../domain/onboarding_step.dart';
import '../widgets/intro_logo.dart';

/// Poppins styles measured from Figma frame 82-1669. The family is repeated
/// here so these spans render identically even outside the app theme.
class _MobileNumberStyles {
  static final TextStyle heading = AppTypography.heading24.copyWith(
    fontFamily: AppTypography.poppins,
    color: AppColors.neutral900,
  );
  static final TextStyle subtitle = AppTypography.subtitle14.copyWith(
    fontFamily: AppTypography.poppins,
  );
  static final TextStyle phone = AppTypography.phoneValue.copyWith(
    fontFamily: AppTypography.poppins,
    fontSize: 16,
    height: 20 / 16,
    color: AppColors.neutral900,
  );
}

/// Screen 3 — "Enter your mobile number" (step 2/8).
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
        header: ProgressHeader(
          step: OnboardingSteps.mobileNumber,
          totalSteps: OnboardingSteps.total,
          routePath: AppRoutes.mobileNumber,
          backSemanticsLabel: l10n.backButtonLabel,
          onBack: () => handleOnboardingBack(context, ref, didPop: false),
        ),
        body: Column(
          children: [
            const SizedBox(height: AppSpacing.xxl),
            const IntroLogo(height: 50),
            const SizedBox(height: AppSpacing.xl5),
            Image.asset(
              'assets/images/mobile_phone.png',
              width: 224,
              height: 245,
              filterQuality: FilterQuality.medium,
              excludeFromSemantics: true,
            ),
            const SizedBox(height: AppSpacing.xxl),
            Text(
              l10n.mobileTitle,
              textAlign: TextAlign.center,
              style: _MobileNumberStyles.heading,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.mobileSubtitle,
              textAlign: TextAlign.center,
              style: _MobileNumberStyles.subtitle,
            ),
            const SizedBox(height: AppSpacing.xl8),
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
        ),
        bottom: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            PrimaryButton(
              label: l10n.verify,
              onPressed: _phoneComplete ? _verify : null,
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
      borderRadius: AppRadii.smAll,
      borderSide: BorderSide(color: AppColors.neutral500),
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
