import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/onboarding/application/onboarding_notifier.dart';
import '../../features/onboarding/domain/onboarding_step.dart';
import '../widgets/pop_scope.dart';
import 'app_routes.dart';

/// The one back handler shared by every in-app arrow and by system back.
///
/// [didPop] is true when the system already handled the pop, so the handler
/// only keeps the notifier step in sync. It is false for an in-app arrow, so
/// the handler performs the pop itself.
void handleOnboardingBack(
  BuildContext context,
  WidgetRef ref, {
  required bool didPop,
  bool isBusy = false,
}) {
  if (isBusy) return;

  final String location = GoRouterState.of(context).uri.path;
  ref.read(onboardingProvider.notifier).setStep(_stepAfterBack(location));
  if (!didPop) context.pop();
}

/// Wraps an onboarding screen so system back goes through [handleOnboardingBack].
///
/// [isBusy] blocks back only while a stub navigation delay is in flight.
class OnboardingPopScope extends StatelessWidget {
  const OnboardingPopScope({
    required this.child,
    this.isBusy = false,
    super.key,
  });

  final Widget child;
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (BuildContext context, WidgetRef ref, _) => PopScope(
        canPop: !isBusy,
        onPopInvoked: (bool didPop) => handleOnboardingBack(
          context,
          ref,
          didPop: didPop,
          isBusy: isBusy,
        ),
        child: child,
      ),
    );
  }
}

int _stepAfterBack(String location) {
  switch (location) {
    case AppRoutes.otp:
      return OnboardingSteps.mobileNumber;
    case AppRoutes.aboutYou:
      return OnboardingSteps.otp;
    case AppRoutes.periodPain:
      return OnboardingSteps.aboutYou;
    case AppRoutes.questionOne:
      return OnboardingSteps.periodPain;
    case AppRoutes.questionTwo:
      return OnboardingSteps.symptoms;
    case AppRoutes.questionThree:
      return OnboardingSteps.medications;
    default:
      return 0;
  }
}
