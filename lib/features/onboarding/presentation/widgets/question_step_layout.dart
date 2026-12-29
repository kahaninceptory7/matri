import 'package:flutter/material.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/router/onboarding_navigation.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/lavender_button.dart';
import '../../../../core/widgets/onboarding_progress_bar.dart';
import '../../../../core/widgets/onboarding_scaffold.dart';
import '../../../../core/widgets/selectable_option_card.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/onboarding_option.dart';
import '../../domain/onboarding_step.dart';
import 'option_label.dart';

/// Shared layout for the three multi-select steps (5/7, 6/7, 7/7).
class QuestionStepLayout extends StatelessWidget {
  const QuestionStepLayout({
    required this.step,
    required this.title,
    required this.options,
    required this.selected,
    required this.onToggle,
    required this.onContinue,
    required this.onBack,
    this.onSkip,
    super.key,
  });

  final int step;
  final String title;
  final List<OnboardingOption> options;
  final Set<String> selected;
  final ValueChanged<String> onToggle;
  final VoidCallback onContinue;
  final VoidCallback onBack;
  final VoidCallback? onSkip;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return OnboardingPopScope(
      child: OnboardingScaffold(
        header: OnboardingProgressBar(
          step: step,
          totalSteps: OnboardingSteps.total,
          routePath: _routePath(step),
          backSemanticsLabel: l10n.backButtonLabel,
          onBack: onBack,
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            //const SizedBox(height: AppSpacing.md),
            Text(title, style: AppTypography.heading18),
            const SizedBox(height: AppSpacing.xl7),
            for (int i = 0; i < options.length; i++) ...[
              if (i > 0) const SizedBox(height: AppSpacing.optionGap),
              SelectableOptionCard(
                label: onboardingOptionLabel(l10n, options[i].id),
                iconAsset: options[i].iconAsset,
                selected: selected.contains(options[i].id),
                onTap: () => onToggle(options[i].id),
              ),
            ],
          ],
        ),
        bottom: Column(
          children: [
            LavenderButton(
              label: l10n.continueLabel,
              onPressed: selected.isEmpty ? null : onContinue,
            ),
            const SizedBox(height: 8),
            _SkipButton(label: l10n.skipLabel, onPressed: onSkip!),
            const SizedBox(height: 24)
          ],
        ),
      ),
    );
  }
}

String _routePath(int step) => switch (step) {
      OnboardingSteps.symptoms => AppRoutes.questionOne,
      OnboardingSteps.medications => AppRoutes.questionTwo,
      OnboardingSteps.conditions => AppRoutes.questionThree,
      _ => AppRoutes.aboutYou,
    };

class _SkipButton extends StatelessWidget {
  const _SkipButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      width: double.infinity,
      child: Material(
        color: Colors.transparent,
        borderRadius: AppRadii.pillAll,
        child: InkWell(
          borderRadius: AppRadii.pillAll,
          onTap: onPressed,
          child: Center(
            child: Text(
              label,
              style: AppTypography.button16.copyWith(color: AppColors.neutral600),
            ),
          ),
        ),
      ),
    );
  }
}
