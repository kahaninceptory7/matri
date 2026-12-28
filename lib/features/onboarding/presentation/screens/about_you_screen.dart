import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/router/onboarding_navigation.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/labeled_text_field.dart';
import '../../../../core/widgets/lavender_button.dart';
import '../../../../core/widgets/onboarding_scaffold.dart';
import '../../../../core/widgets/onboarding_progress_bar.dart';
import '../../../../core/widgets/terms_footer.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../application/onboarding_notifier.dart';
import '../../domain/onboarding_step.dart';

/// Screen 3 — "Basic details" (step 3/7, Figma `468:3758`).
///
/// Date of birth, height and weight are inert placeholders for now; their
/// pickers arrive in the next iteration.
class AboutYouScreen extends ConsumerStatefulWidget {
  const AboutYouScreen({super.key});

  @override
  ConsumerState<AboutYouScreen> createState() => _AboutYouScreenState();
}

class _AboutYouScreenState extends ConsumerState<AboutYouScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final state = ref.read(onboardingProvider);
    _emailController.text = state.email;
    _nameController.text = state.fullName;
  }

  @override
  void dispose() {
    _emailController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    return OnboardingPopScope(
      child: OnboardingScaffold(
        background: Builder(
          builder: (BuildContext context) {
            final double scale = MediaQuery.sizeOf(context).width / 393;
            final double bottomInset = MediaQuery.viewPaddingOf(context).bottom;
            return Positioned(
              left: 12 * scale,
              right: 12 * scale,
              top: 161 * scale,
              bottom: -bottomInset,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.surfaceLavender,
                  borderRadius: AppRadii.fieldAll,
                  border: Border.all(color: AppColors.surfaceBorder),
                ),
              ),
            );
          },
        ),
        horizontalPadding: AppSpacing.aboutInset,
        header: OnboardingProgressBar(
          step: OnboardingSteps.aboutYou,
          totalSteps: OnboardingSteps.total,
          routePath: AppRoutes.aboutYou,
          backSemanticsLabel: l10n.backButtonLabel,
          onBack: () => handleOnboardingBack(context, ref, didPop: false),
        ),
        body: Builder(
          builder: (BuildContext context) {
            final double scale = MediaQuery.sizeOf(context).width / 393;
            double s(double v) => v * scale;
            final TextStyle label20 = AppTypography.fieldLabel20.copyWith(
              fontFamily: AppTypography.poppins,
              fontSize: 20 * scale,
            );
            final TextStyle placeholder16 = AppTypography.fieldValue16.copyWith(
              fontFamily: AppTypography.poppins,
              fontSize: 16 * scale,
              color: AppColors.placeholder,
            );

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: s(17)),
                Transform.translate(
                  offset: Offset(-s(6), 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.aboutYouTitle,
                        maxLines: 1,
                        style: AppTypography.heading24.copyWith(
                          fontFamily: AppTypography.poppins,
                          fontSize: 24 * scale,
                        ),
                      ),
                      Text(
                        l10n.aboutYouSubtitle,
                        maxLines: 1,
                        style: AppTypography.subtitle14.copyWith(
                          fontFamily: AppTypography.poppins,
                          fontSize: 14 * scale,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: s(41)),
                LabeledTextField(
                  label: l10n.emailAddress,
                  hint: l10n.emailHint,
                  semanticsLabel: l10n.emailAddress,
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  height: s(50),
                  padding: EdgeInsets.fromLTRB(s(17), 0, s(14), 0),
                  onChanged: (String value) =>
                      ref.read(onboardingProvider.notifier).setEmail(value),
                  suffix: Image.asset(
                    'assets/images/ic_google.png',
                    width: s(20),
                    height: s(20),
                    excludeFromSemantics: true,
                  ),
                ),
                SizedBox(height: s(18)),
                LabeledTextField(
                  label: l10n.fullName,
                  hint: l10n.fullNameHint,
                  semanticsLabel: l10n.fullName,
                  controller: _nameController,
                  labelStyle: label20,
                  height: s(48),
                  padding: EdgeInsets.symmetric(horizontal: s(20)),
                  onChanged: (String value) =>
                      ref.read(onboardingProvider.notifier).setFullName(value),
                ),
                SizedBox(height: s(15)),
                Text(l10n.dateOfBirth, style: label20),
                SizedBox(height: s(10)),
                _StaticField(
                  text: l10n.dateOfBirthHint,
                  style: placeholder16,
                  height: s(48),
                  padding: EdgeInsets.fromLTRB(s(19), 0, s(14), 0),
                  suffix: Image.asset(
                    'assets/images/ic_calendar.png',
                    width: s(19),
                    height: s(20),
                    excludeFromSemantics: true,
                  ),
                ),
                SizedBox(height: s(14)),
                Row(
                  children: [
                    Expanded(child: Text(l10n.height, style: label20)),
                    SizedBox(width: s(9)),
                    Expanded(child: Text(l10n.weight, style: label20)),
                  ],
                ),
                SizedBox(height: s(5)),
                Row(
                  children: [
                    Expanded(
                      child: _StaticField(
                        text: l10n.heightPlaceholder,
                        style: placeholder16,
                        height: s(48),
                      ),
                    ),
                    SizedBox(width: s(9)),
                    Expanded(
                      child: _StaticField(
                        text: l10n.weightPlaceholder,
                        style: placeholder16,
                        height: s(48),
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
        bottom: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5),
          child: LavenderButton(
            height: 48,
            radius: 26,
            label: l10n.continueLabel,
            onPressed: () => context.push(AppRoutes.periodPain),
          ),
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

/// Inert outlined placeholder used by the date, height and weight fields until
/// their pickers are implemented in the next iteration.
class _StaticField extends StatelessWidget {
  const _StaticField({
    required this.text,
    required this.style,
    required this.height,
    this.padding = EdgeInsets.zero,
    this.suffix,
    super.key,
  });

  final String text;
  final TextStyle style;
  final double height;
  final EdgeInsetsGeometry padding;
  final Widget? suffix;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: AppRadii.fieldAll,
        border: Border.all(color: AppColors.lavender200),
      ),
      padding: padding,
      child: suffix == null
          ? FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(text, style: style),
            )
          : Row(
              children: [
                Expanded(
                  child: Text(
                    text,
                    style: style,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                suffix!,
              ],
            ),
    );
  }
}
