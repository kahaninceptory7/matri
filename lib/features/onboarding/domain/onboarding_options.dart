import 'onboarding_option.dart';

/// Single source of truth for the answers offered on each question step.
abstract final class OnboardingOptions {
  static const List<OnboardingOption> symptoms = [
    OnboardingOption(id: 'cramps'),
    OnboardingOption(id: 'backPain'),
    OnboardingOption(id: 'moodSwings'),
    OnboardingOption(id: 'bloating'),
    OnboardingOption(id: 'others'),
  ];

  static const List<OnboardingOption> medications = [
    OnboardingOption(id: 'emergencyPills'),
    OnboardingOption(id: 'pcosMedication'),
    OnboardingOption(id: 'fertilityMedicines'),
    OnboardingOption(id: 'hormonalOralInjections'),
    OnboardingOption(id: 'others'),
  ];

  static const List<OnboardingOption> conditions = [
    OnboardingOption(id: 'thyroid'),
    OnboardingOption(id: 'pcos'),
    OnboardingOption(id: 'diabetes'),
    OnboardingOption(id: 'lowIron'),
    OnboardingOption(id: 'others'),
  ];
}
