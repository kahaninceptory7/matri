import 'onboarding_option.dart';

/// Single source of truth for the answers offered on each question step.
abstract final class OnboardingOptions {
  static const List<OnboardingOption> symptoms = [
    OnboardingOption(id: 'cramps', iconAsset: 'assets/svgs/01-period-cramps.svg'),
    OnboardingOption(id: 'backPain', iconAsset: 'assets/svgs/02-back-pain.svg'),
    OnboardingOption(id: 'moodSwings', iconAsset: 'assets/svgs/03-mood-swings.svg'),
    OnboardingOption(id: 'bloating', iconAsset: 'assets/svgs/04-bloating.svg'),
    OnboardingOption(id: 'others', iconAsset: 'assets/svgs/13-other.svg'),
  ];

  static const List<OnboardingOption> medications = [
    OnboardingOption(id: 'emergencyPills', iconAsset: 'assets/svgs/05-emergency-pills.svg'),
    OnboardingOption(id: 'pcosMedication', iconAsset: 'assets/svgs/06-pcos-medication.svg'),
    OnboardingOption(id: 'fertilityMedicines', iconAsset: 'assets/svgs/07-fertility-medication.svg'),
    OnboardingOption(id: 'hormonalOralInjections', iconAsset: 'assets/svgs/08-hormonal-pills-injections.svg'),
    OnboardingOption(id: 'others', iconAsset: 'assets/svgs/13-other.svg'),
  ];

  static const List<OnboardingOption> conditions = [
    OnboardingOption(id: 'thyroid', iconAsset: 'assets/svgs/09-thyroid.svg'),
    OnboardingOption(id: 'pcos', iconAsset: 'assets/svgs/10-pcos-pcod.svg'),
    OnboardingOption(id: 'diabetes', iconAsset: 'assets/svgs/11-diabetes-insulin-resistance.svg'),
    OnboardingOption(id: 'lowIron', iconAsset: 'assets/images/ic_condition_low_iron.png'),
    OnboardingOption(id: 'others', iconAsset: 'assets/svgs/13-other.svg'),
  ];
}
