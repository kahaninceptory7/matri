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

/// Screen 7 — medications and contraceptives (step 7/8).
class QuestionTwoScreen extends ConsumerStatefulWidget {
  const QuestionTwoScreen({super.key});

  @override
  ConsumerState<QuestionTwoScreen> createState() => _MedicationsScreenState();
}

class _MedicationsScreenState extends ConsumerState<QuestionTwoScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref
          .read(onboardingProvider.notifier)
          .setStep(OnboardingSteps.medications);
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Set<String> selected = ref.watch(
      onboardingProvider.select((state) => state.medications),
    );

    return QuestionStepLayout(
      step: OnboardingSteps.medications,
      title: l10n.medicationsTitle,
      options: OnboardingOptions.medications,
      selected: selected,
      onToggle: ref.read(onboardingProvider.notifier).toggleMedication,
      onContinue: () => context.push(AppRoutes.questionThree),
      onSkip: () => context.push(AppRoutes.questionThree),
      onBack: () => handleOnboardingBack(context, ref, didPop: false),
    );
  }
}
