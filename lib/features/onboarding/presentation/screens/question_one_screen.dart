import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/router/onboarding_navigation.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../application/onboarding_notifier.dart';
import '../../domain/onboarding_options.dart';
import '../../domain/onboarding_step.dart';
import '../widgets/question_step_layout.dart';

/// Screen 6 — symptoms (step 6/8).
class QuestionOneScreen extends ConsumerStatefulWidget {
  const QuestionOneScreen({super.key});

  @override
  ConsumerState<QuestionOneScreen> createState() => _SymptomsScreenState();
}

class _SymptomsScreenState extends ConsumerState<QuestionOneScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(onboardingProvider.notifier).setStep(OnboardingSteps.symptoms);
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Set<String> selected = ref.watch(
      onboardingProvider.select((state) => state.symptoms),
    );

    return QuestionStepLayout(
      step: OnboardingSteps.symptoms,
      title: l10n.symptomsTitle,
      options: OnboardingOptions.symptoms,
      selected: selected,
      onToggle: ref.read(onboardingProvider.notifier).toggleSymptom,
      onContinue: () => context.push(AppRoutes.questionTwo),
      onSkip: () => context.push(AppRoutes.questionTwo),
      onBack: () => handleOnboardingBack(context, ref, didPop: false),
    );
  }
}
