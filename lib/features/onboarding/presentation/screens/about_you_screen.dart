import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/router/onboarding_navigation.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/height_picker_dialog.dart';
import '../../../../core/widgets/labeled_text_field.dart';
import '../../../../core/widgets/lavender_button.dart';
import '../../../../core/widgets/onboarding_progress_bar.dart';
import '../../../../core/widgets/onboarding_scaffold.dart';
import '../../../../core/widgets/terms_footer.dart';
import '../../../../core/widgets/weight_picker_dialog.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../application/onboarding_notifier.dart';
import '../../domain/onboarding_step.dart';

/// Screen 3 — "Basic details" (step 3/7, Figma `468:3758`).
///
/// Date of birth opens a calendar popup; height and weight are still inert
/// placeholders until their pickers are implemented.
class AboutYouScreen extends ConsumerStatefulWidget {
  const AboutYouScreen({super.key});

  @override
  ConsumerState<AboutYouScreen> createState() => _AboutYouScreenState();
}

class _AboutYouScreenState extends ConsumerState<AboutYouScreen> {
  static final DateFormat _dobFormat = DateFormat('dd/MM/yyyy');

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _dobController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final state = ref.read(onboardingProvider);
    _emailController.text = state.email;
    _nameController.text = state.fullName;
    _dobController.text = state.dateOfBirth;
  }

  @override
  void dispose() {
    _emailController.dispose();
    _nameController.dispose();
    _dobController.dispose();
    super.dispose();
  }

  bool _isPickingDob = false;
  bool _isPickingHeight = false;
  bool _isPickingWeight = false;

  Future<void> _pickWeight() async {
    if (_isPickingWeight) return;
    _isPickingWeight = true;
    try {
      final AppLocalizations l10n = AppLocalizations.of(context);
      final String current = ref.read(onboardingProvider).weight;
      final String? picked = await showMatriWeightPicker(
        context: context,
        initialWeight: current,
        title: l10n.weight,
        confirmText: l10n.okLabel,
        cancelText: l10n.cancelLabel,
      );
      if (!mounted || picked == null) return;
      ref.read(onboardingProvider.notifier).setWeight(picked);
    } finally {
      _isPickingWeight = false;
    }
  }

  Future<void> _pickHeight() async {
    if (_isPickingHeight) return;
    _isPickingHeight = true;
    try {
      final AppLocalizations l10n = AppLocalizations.of(context);
      final String current = ref.read(onboardingProvider).height;
      final String? picked = await showMatriHeightPicker(
        context: context,
        initialHeight: current,
        title: l10n.height,
        confirmText: l10n.okLabel,
        cancelText: l10n.cancelLabel,
      );
      if (!mounted || picked == null) return;
      ref.read(onboardingProvider.notifier).setHeight(picked);
    } finally {
      _isPickingHeight = false;
    }
  }

  Future<void> _pickDateOfBirth() async {
    // Outer GestureDetector and inner TextField can both fire for one tap.
    if (_isPickingDob) return;
    _isPickingDob = true;
    try {
      final AppLocalizations l10n = AppLocalizations.of(context);
      final DateTime now = DateTime.now();
      final DateTime today = DateTime(now.year, now.month, now.day);
      final DateTime firstDate = DateTime(1900);

      DateTime? saved;
      final String currentDob = ref.read(onboardingProvider).dateOfBirth;
      if (currentDob.isNotEmpty) {
        try {
          final DateTime parsed = _dobFormat.parseStrict(currentDob);
          if (!parsed.isBefore(firstDate) && !parsed.isAfter(today)) {
            saved = parsed;
          }
        } on FormatException {
          // Ignore malformed stored values and open on today instead.
        }
      }

      final DateTime? picked = await showDatePicker(
        context: context,
        initialDate: saved ?? today,
        firstDate: firstDate,
        lastDate: today,
        confirmText: l10n.okLabel,
        cancelText: l10n.cancelLabel,
      );
      if (!mounted || picked == null) return;

      final String formatted = _dobFormat.format(picked);
      _dobController.text = formatted;
      ref.read(onboardingProvider.notifier).setDateOfBirth(formatted);
    } finally {
      _isPickingDob = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String heightValue =
        ref.watch(onboardingProvider.select((s) => s.height));
    final String weightValue =
        ref.watch(onboardingProvider.select((s) => s.weight));

    return OnboardingPopScope(
      child: OnboardingScaffold(
        scrollableBody: false,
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
            TextStyle label16 = AppTypography.fieldLabel16;
            final TextStyle placeholder16 = AppTypography.fieldValue14.copyWith(
              color: AppColors.placeholder,
            );

            return Padding(
              padding: const EdgeInsets.only(top: 24, bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: AppSpacing.xxl - s(6),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.aboutYouTitle,
                          maxLines: 1,
                          style: AppTypography.heading18.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          l10n.aboutYouSubtitle,
                          maxLines: 1,
                          style: AppTypography.subtitle14.copyWith(
                            fontFamily: AppTypography.poppins,
                            fontSize: 14,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: s(20)),
                  Flexible(
                    child: Container(
                      margin: EdgeInsets.symmetric(horizontal: s(20)),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceLavender,
                        borderRadius: AppRadii.fieldAll,
                        border: Border.all(color: AppColors.surfaceBorder),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: SingleChildScrollView(
                        padding: EdgeInsets.symmetric(
                          horizontal: 16 * scale,
                          vertical: 20 * scale,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            LabeledTextField(
                              label: l10n.emailAddress,
                              hint: l10n.emailHint,
                              semanticsLabel: l10n.emailAddress,
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              padding: EdgeInsets.fromLTRB(s(17), 0, s(14), 0),
                              onChanged: (String value) => ref
                                  .read(onboardingProvider.notifier)
                                  .setEmail(value),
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
                              padding: EdgeInsets.symmetric(horizontal: s(20)),
                              onChanged: (String value) => ref
                                  .read(onboardingProvider.notifier)
                                  .setFullName(value),
                            ),
                            SizedBox(height: s(18)),
                            GestureDetector(
                              behavior: HitTestBehavior.translucent,
                              onTap: _pickDateOfBirth,
                              child: LabeledTextField(
                                key: const Key('dob-field'),
                                label: l10n.dateOfBirth,
                                hint: l10n.dateOfBirthHint,
                                semanticsLabel: l10n.dateOfBirth,
                                controller: _dobController,
                                readOnly: true,
                                semanticsButton: true,
                                onTap: _pickDateOfBirth,
                                labelStyle: label16,
                                height: s(50),
                                padding: EdgeInsets.fromLTRB(
                                    s(19), 0, s(14), 0),
                                suffix: Image.asset(
                                  'assets/images/ic_calendar.png',
                                  width: s(19),
                                  height: s(20),
                                  excludeFromSemantics: true,
                                ),
                              ),
                            ),
                            SizedBox(height: s(18)),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(l10n.height, style: label16),
                                ),
                                SizedBox(width: s(9)),
                                Expanded(
                                  child: Text(l10n.weight, style: label16),
                                ),
                              ],
                            ),
                            SizedBox(height: s(10)),
                            Row(
                              children: [
                                Expanded(
                                  child: _StaticField(
                                    key: const Key('height-field'),
                                    text: heightValue.isEmpty
                                        ? l10n.heightPlaceholder
                                        : heightValue,
                                    style: heightValue.isEmpty
                                        ? placeholder16
                                        : AppTypography.fieldValue14.copyWith(
                                            color: AppColors.black,
                                          ),
                                    height: s(48),
                                    semanticsLabel: l10n.height,
                                    onTap: _pickHeight,
                                  ),
                                ),
                                SizedBox(width: s(9)),
                                Expanded(
                                  child: _StaticField(
                                    key: const Key('weight-field'),
                                    text: weightValue.isEmpty
                                        ? l10n.weightPlaceholder
                                        : weightValue,
                                    style: weightValue.isEmpty
                                        ? placeholder16
                                        : AppTypography.fieldValue14.copyWith(
                                            color: AppColors.black,
                                          ),
                                    height: s(48),
                                    semanticsLabel: l10n.weight,
                                    onTap: _pickWeight,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        bottom:  LavenderButton(
          radius: 26,
          label: l10n.continueLabel,
          onPressed: () => context.push(AppRoutes.periodPain),
        ),
        footer: TermsFooter(
          prefix: "",
          termsLabel: "",
          middle: "",
          privacyLabel: "",
          onTermsTap: () {},
          onPrivacyTap: () {},
        ),
      ),
    );
  }
}

/// Outlined interactive value box used by the height and weight fields.
class _StaticField extends StatelessWidget {
  const _StaticField({
    required this.text,
    required this.style,
    required this.height,
    this.semanticsLabel,
    this.onTap,
    super.key,
  });

  final String text;
  final TextStyle style;
  final double height;
  final String? semanticsLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final Widget box = Container(
      height: height,
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: AppRadii.fieldAll,
        border: Border.all(color: AppColors.lavender200),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(text, style: style),
      ),
    );
    if (onTap == null) return box;
    return Semantics(
      button: true,
      label: semanticsLabel,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.fieldAll,
        child: box,
      ),
    );
  }
}
