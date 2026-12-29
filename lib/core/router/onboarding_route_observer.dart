import 'package:flutter/services.dart';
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
  AppRoutes.periodPain,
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
      _dismissKeyboardIfNeeded(activeStepPath.value);
    }
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (_isStep(route.settings.name)) {
      final String? previous = previousRoute?.settings.name;
      activeStepPath.value = _isStep(previous) ? previous : null;
      _dismissKeyboardIfNeeded(activeStepPath.value);
    }
  }

  static bool _isStep(String? path) => path != null && _stepPaths.contains(path);

  void _dismissKeyboardIfNeeded(String? path) {
    if (path != AppRoutes.mobileNumber && path != AppRoutes.otp) return;
    // After the frame so Flutter's modal-route FocusScope restore loses first.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final NavigatorState? nav = navigator;
      if (nav == null || !nav.mounted) return;
      FocusScope.of(nav.context).unfocus();
      SystemChannels.textInput.invokeMethod<void>('TextInput.hide');
    });
  }
}
