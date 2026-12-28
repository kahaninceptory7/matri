import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/router/onboarding_navigation.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../application/onboarding_notifier.dart';
import '../../domain/onboarding_options.dart';
import '../../domain/onboarding_step.dart';
import '../widgets/question_step_layout.dart';

/// Screen 8 — health conditions (step 8/8).
class QuestionThreeScreen extends ConsumerStatefulWidget {
  const QuestionThreeScreen({super.key});

  @override
  ConsumerState<QuestionThreeScreen> createState() => _ConditionsScreenState();
}

class _ConditionsScreenState extends ConsumerState<QuestionThreeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(onboardingProvider.notifier).setStep(OnboardingSteps.conditions);
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Set<String> selected = ref.watch(
      onboardingProvider.select((state) => state.conditions),
    );

    return QuestionStepLayout(
      step: OnboardingSteps.conditions,
      title: l10n.conditionsTitle,
      options: OnboardingOptions.conditions,
      selected: selected,
      onToggle: ref.read(onboardingProvider.notifier).toggleCondition,
      // The flow ends here: the home screen is not part of this task.
      onContinue: () {},
      onSkip: () {},
      onBack: () => handleOnboardingBack(context, ref, didPop: false),
    );
  }
}
