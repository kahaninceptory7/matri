import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/router/onboarding_navigation.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/labeled_text_field.dart';
import '../../../../core/widgets/onboarding_scaffold.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/progress_header.dart';
import '../../../../core/widgets/terms_footer.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../application/onboarding_notifier.dart';
import '../../domain/indian_cities.dart';
import '../../domain/onboarding_step.dart';

/// Screen 5 — "About You" (step 5/8).
class AboutYouScreen extends ConsumerStatefulWidget {
  const AboutYouScreen({super.key});

  @override
  ConsumerState<AboutYouScreen> createState() => _AboutYouScreenState();
}

class _AboutYouScreenState extends ConsumerState<AboutYouScreen> {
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

  Future<void> _pickDate() async {
    final DateTime now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year - 25, now.month, now.day),
      firstDate: DateTime(1940),
      lastDate: now,
    );
    if (picked == null) return;
    final String formatted = DateFormat('dd/MM/yyyy').format(picked);
    _dobController.text = formatted;
    ref.read(onboardingProvider.notifier).setDateOfBirth(formatted);
  }

  Future<void> _pickCity() async {
    final String? picked = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.white,
      builder: (BuildContext context) => _CitySheet(),
    );
    if (picked == null) return;
    ref.read(onboardingProvider.notifier).setCity(picked);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String city = ref.watch(
      onboardingProvider.select((state) => state.city),
    );

    return OnboardingPopScope(
      child: OnboardingScaffold(
        horizontalPadding: AppSpacing.aboutInset,
        header: ProgressHeader(
          step: OnboardingSteps.aboutYou,
          totalSteps: OnboardingSteps.total,
          backSemanticsLabel: l10n.backButtonLabel,
          onBack: () => handleOnboardingBack(context, ref, didPop: false),
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.aboutYouTitle, style: AppTypography.heading24),
            const SizedBox(height: AppSpacing.xs),
            Text(l10n.aboutYouSubtitle, style: AppTypography.fieldLabel20),
            const SizedBox(height: AppSpacing.xl),
            LabeledTextField(
              dense: true,
              label: l10n.emailAddress,
              hint: l10n.emailHint,
              semanticsLabel: l10n.emailAddress,
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              onChanged: (String value) =>
                  ref.read(onboardingProvider.notifier).setEmail(value),
              suffix: Image.asset(
                'assets/images/ic_google.png',
                width: 20,
                height: 20,
                excludeFromSemantics: true,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            LabeledTextField(
              accented: true,
              label: l10n.fullName,
              hint: l10n.fullNameHint,
              semanticsLabel: l10n.fullName,
              controller: _nameController,
              onChanged: (String value) =>
                  ref.read(onboardingProvider.notifier).setFullName(value),
            ),
            const SizedBox(height: AppSpacing.md),
            LabeledTextField(
              accented: true,
              label: l10n.dateOfBirth,
              hint: l10n.dateOfBirthHint,
              semanticsLabel: l10n.dateOfBirth,
              controller: _dobController,
              readOnly: true,
              onTap: _pickDate,
              suffix: Image.asset(
                'assets/images/ic_calendar.png',
                width: 19,
                height: 20,
                excludeFromSemantics: true,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(l10n.location, style: AppTypography.fieldLabel20),
            const SizedBox(height: AppSpacing.sm),
            Semantics(
              button: true,
              label: l10n.location,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _pickCity,
                child: Container(
                  height: 50,
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  alignment: Alignment.centerLeft,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(5),
                    border: Border.all(color: AppColors.black),
                  ),
                  child: Text(
                    city.isEmpty ? l10n.cityHint : city,
                    style: AppTypography.fieldValue20.copyWith(
                      color:
                          city.isEmpty ? AppColors.hint : AppColors.neutral950,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        bottom: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            PrimaryButton(
              label: l10n.next,
              onPressed: () => context.push(AppRoutes.symptoms),
            ),
            const SizedBox(height: AppSpacing.xl4),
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

class _CitySheet extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        itemCount: IndianCities.all.length,
        itemBuilder: (BuildContext context, int index) {
          final String city = IndianCities.all[index];
          return ListTile(
            title: Text(city, style: AppTypography.fieldValue20),
            onTap: () => Navigator.of(context).pop(city),
          );
        },
      ),
    );
  }
}
