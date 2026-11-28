import 'package:meta/meta.dart';

/// One selectable answer on a question step.
///
/// The label lives in the ARB files; [id] is what the onboarding state stores.
@immutable
class OnboardingOption {
  const OnboardingOption({
    required this.id,
    required this.iconAsset,
  });

  final String id;

  /// Centred, icon-only Figma export, e.g. `assets/images/ic_symptom_cramps.png`.
  final String iconAsset;
}
