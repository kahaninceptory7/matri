import '../../../../l10n/generated/app_localizations.dart';

/// Maps a domain option id to its localized label.
///
/// Keeps the ARB lookup out of the widgets and the copy out of the domain.
String onboardingOptionLabel(AppLocalizations l10n, String id) {
  switch (id) {
    case 'cramps':
      return l10n.symptomCramps;
    case 'backPain':
      return l10n.symptomBackPain;
    case 'moodSwings':
      return l10n.symptomMoodSwings;
    case 'bloating':
      return l10n.symptomBloating;
    case 'emergencyPills':
      return l10n.medicationEmergencyPills;
    case 'pcosMedication':
      return l10n.medicationPcosMedication;
    case 'fertilityMedicines':
      return l10n.medicationFertilityMedicines;
    case 'hormonalOralInjections':
      return l10n.medicationHormonalOralInjections;
    case 'lowIron':
      return l10n.conditionLowIron;
    case 'pcos':
      return l10n.conditionPcos;
    case 'diabetes':
      return l10n.conditionDiabetes;
    case 'thyroid':
      return l10n.conditionThyroid;
    case 'others':
      return l10n.optionOthers;
    default:
      return id;
  }
}
