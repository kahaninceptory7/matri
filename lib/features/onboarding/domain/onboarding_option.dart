import 'package:meta/meta.dart';

/// One selectable answer on a question step.
///
/// The label lives in the ARB files; [id] is what the onboarding state stores.
@immutable
class OnboardingOption {
  const OnboardingOption({
    required this.id,
    this.iconAsset = '',
  });

  final String id;

  /// Centred icon asset (PNG/SVG path later). Empty shows a placeholder disc.
  final String iconAsset;
}
