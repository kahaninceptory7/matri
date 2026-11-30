import 'onboarding_option.dart';

/// Single source of truth for the answers offered on each question step.
abstract final class OnboardingOptions {
  static const List<OnboardingOption> symptoms = [
    OnboardingOption(
      id: 'cramps',
      iconAsset: 'assets/images/q1_img_1.png',
    ),
    OnboardingOption(
      id: 'backPain',
      iconAsset: 'assets/images/q1_img_2.png',
    ),
    OnboardingOption(
      id: 'moodSwings',
      iconAsset: 'assets/images/q1_img_3.png',
    ),
    OnboardingOption(
      id: 'bloating',
      iconAsset: 'assets/images/q1_img_4.png',
    ),
    OnboardingOption(
      id: 'fatigue',
      iconAsset: 'assets/images/q1_img_5.png',
    ),
  ];

  static const List<OnboardingOption> medications = [
    OnboardingOption(
      id: 'emergencyPills',
      iconAsset: 'assets/images/q2_img_1.png',
    ),
    OnboardingOption(
      id: 'pcosMedication',
      iconAsset: 'assets/images/q2_img_2.png',
    ),
    OnboardingOption(
      id: 'fertilityMedicines',
      iconAsset: 'assets/images/q2_img_3.png',
    ),
    OnboardingOption(
      id: 'copperT',
      iconAsset: 'assets/images/q2_img_4.png',
    ),
    OnboardingOption(
      id: 'periodDelayPills',
      iconAsset: 'assets/images/q2_img_5.png',
    ),
  ];

  static const List<OnboardingOption> conditions = [
    OnboardingOption(
      id: 'lowIron',
      iconAsset: 'assets/images/q3_img_1.png',
    ),
    OnboardingOption(
      id: 'pcos',
      iconAsset: 'assets/images/q3_img_2.png',
    ),
    OnboardingOption(
      id: 'diabetes',
      iconAsset: 'assets/images/q3_img_3.png',
    ),
    OnboardingOption(
      id: 'endometriosis',
      iconAsset: 'assets/images/q3_img_4.png',
    ),
    OnboardingOption(
      id: 'adenomyosis',
      iconAsset: 'assets/images/q3_img_5.png',
    ),
  ];
}
