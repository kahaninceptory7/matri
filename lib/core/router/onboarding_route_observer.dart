import 'package:flutter/widgets.dart';

import 'app_routes.dart';

/// The onboarding step route currently on top, or null outside the steps.
///
/// Progress headers listen to this so re-entering a step via Back animates the
/// bar from the step being left. Transient routes such as the date picker or
/// city sheet do not change it.
final ValueNotifier<String?> activeStepPath = ValueNotifier<String?>(null);

const Set<String> _stepPaths = <String>{
  AppRoutes.mobileNumber,
  AppRoutes.otp,
  AppRoutes.aboutYou,
  AppRoutes.questionOne,
  AppRoutes.questionTwo,
  AppRoutes.questionThree,
};

/// Keeps [activeStepPath] in sync with the navigator's step routes.
class OnboardingRouteObserver extends NavigatorObserver {
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (_isStep(route.settings.name)) {
      activeStepPath.value = route.settings.name;
    }
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (_isStep(route.settings.name)) {
      final String? previous = previousRoute?.settings.name;
      activeStepPath.value = _isStep(previous) ? previous : null;
    }
  }

  static bool _isStep(String? path) => path != null && _stepPaths.contains(path);
}
