import 'onboarding_option.dart';

/// Single source of truth for the answers offered on each question step.
abstract final class OnboardingOptions {
  static const List<OnboardingOption> symptoms = [
    OnboardingOption(
      id: 'cramps',
      iconAsset: 'assets/images/ic_symptom_cramps.png',
    ),
    OnboardingOption(
      id: 'backPain',
      iconAsset: 'assets/images/ic_symptom_back_pain.png',
    ),
    OnboardingOption(
      id: 'moodSwings',
      iconAsset: 'assets/images/ic_symptom_mood_swings.png',
    ),
    OnboardingOption(
      id: 'bloating',
      iconAsset: 'assets/images/ic_symptom_bloating.png',
    ),
    OnboardingOption(
      id: 'fatigue',
      iconAsset: 'assets/images/ic_symptom_fatigue.png',
    ),
  ];

  static const List<OnboardingOption> medications = [
    OnboardingOption(
      id: 'emergencyPills',
      iconAsset: 'assets/images/ic_medication_emergency_pills.png',
    ),
    OnboardingOption(
      id: 'pcosMedication',
      iconAsset: 'assets/images/ic_medication_pcos.png',
    ),
    OnboardingOption(
      id: 'fertilityMedicines',
      iconAsset: 'assets/images/ic_medication_fertility.png',
    ),
    OnboardingOption(
      id: 'copperT',
      iconAsset: 'assets/images/ic_medication_copper_t.png',
    ),
    OnboardingOption(
      id: 'periodDelayPills',
      iconAsset: 'assets/images/ic_medication_period_delay.png',
    ),
  ];

  static const List<OnboardingOption> conditions = [
    OnboardingOption(
      id: 'lowIron',
      iconAsset: 'assets/images/ic_condition_low_iron.png',
    ),
    OnboardingOption(
      id: 'pcos',
      iconAsset: 'assets/images/ic_condition_pcos.png',
    ),
    OnboardingOption(
      id: 'diabetes',
      iconAsset: 'assets/images/ic_condition_diabetes.png',
    ),
    OnboardingOption(
      id: 'endometriosis',
      iconAsset: 'assets/images/ic_condition_endometriosis.png',
    ),
    OnboardingOption(
      id: 'adenomyosis',
      iconAsset: 'assets/images/ic_condition_adenomyosis.png',
    ),
  ];
}
