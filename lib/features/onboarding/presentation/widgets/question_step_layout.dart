import 'package:flutter/material.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/router/onboarding_navigation.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/onboarding_scaffold.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/progress_header.dart';
import '../../../../core/widgets/selectable_option_card.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/onboarding_option.dart';
import '../../domain/onboarding_step.dart';
import 'option_label.dart';

/// Shared layout for the three multi-select steps (6/8, 7/8, 8/8).
class QuestionStepLayout extends StatelessWidget {
  const QuestionStepLayout({
    required this.step,
    required this.title,
    required this.options,
    required this.selected,
    required this.onToggle,
    required this.onContinue,
    required this.onBack,
    super.key,
  });

  final int step;
  final String title;
  final List<OnboardingOption> options;
  final Set<String> selected;
  final ValueChanged<String> onToggle;
  final VoidCallback onContinue;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    return OnboardingPopScope(
      child: OnboardingScaffold(
        header: ProgressHeader(
          step: step,
          totalSteps: OnboardingSteps.total,
          routePath: _routePath(step),
          backSemanticsLabel: l10n.backButtonLabel,
          onBack: onBack,
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: AppSpacing.md),
            Text(title, style: AppTypography.questionTitle20),
            const SizedBox(height: AppSpacing.xxl),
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
        bottom: PrimaryButton(
          label: l10n.continueLabel,
          onPressed: selected.isEmpty ? null : onContinue,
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
