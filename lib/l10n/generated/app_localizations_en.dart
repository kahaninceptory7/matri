import 'app_localizations.dart';

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Matri';

  @override
  String get welcomeTitle => 'Welcome To Matri';

  @override
  String get welcomeTagline => 'Matri helps you ease period pain and\nfeel better with personalized care.';

  @override
  String get turnOnNotification => 'Turn on notification';

  @override
  String get anotherTime => 'Another Time';

  @override
  String get letsGetStartedTitle => 'Let’s get you started';

  @override
  String get letsGetStartedSubtitle => 'Login or create an account to get started.';

  @override
  String get mobileTitle => 'Enter Mobile Number';

  @override
  String get mobileSubtitle => 'We will send you a confirmation code';

  @override
  String get mobileNumberLabel => 'Mobile number';

  @override
  String get countryPickerTitle => 'Select country';

  @override
  String get countryPickerSearchHint => 'Search country';

  @override
  String get verify => 'Verify';

  @override
  String get otpTitle => 'Enter OTP Verification';

  @override
  String otpSubtitle(String phoneNumber) {
    return 'We are automatically detecting sms has sent to your mobile number $phoneNumber';
  }

  @override
  String get autoFetchingOtp => 'Auto fetching OTP';

  @override
  String otpDigitLabel(int index, int total) {
    return 'OTP digit $index of $total';
  }

  @override
  String get resendPrompt => 'Don’t receive the OTP? ';

  @override
  String get resendAction => 'Resend';

  @override
  String get aboutYouTitle => 'About You';

  @override
  String get aboutYouSubtitle => 'Let’s get to know you better.';

  @override
  String get emailAddress => 'Email Address';

  @override
  String get emailHint => 'Enter Email Address';

  @override
  String get fullName => 'Full Name';

  @override
  String get fullNameHint => 'Enter Your Name';

  @override
  String get dateOfBirth => 'Date of Birth';

  @override
  String get dateOfBirthHint => 'DD/MM/YYYY';

  @override
  String get location => 'Location';

  @override
  String get cityHint => 'Select your city';

  @override
  String get cityPickerTitle => 'Select your city';

  @override
  String get next => 'Next';

  @override
  String get symptomsTitle => 'What Symptoms do you usually experience in period ?';

  @override
  String get symptomCramps => 'Cramps';

  @override
  String get symptomBackPain => 'Back pain';

  @override
  String get symptomMoodSwings => 'Mood swings';

  @override
  String get symptomBloating => 'Bloating';

  @override
  String get symptomFatigue => 'Fatigue';

  @override
  String get medicationsTitle => 'Have you used any medications or contraceptives that may affect your period?';

  @override
  String get medicationEmergencyPills => 'Emergency Pills';

  @override
  String get medicationPcosMedication => 'PCOS Medication';

  @override
  String get medicationFertilityMedicines => 'Fertility Medicines';

  @override
  String get medicationCopperT => 'Copper-T / IUD';

  @override
  String get medicationPeriodDelayPills => 'Period Delay Pills';

  @override
  String get conditionsTitle => 'Do you currently have, or have you previously been diagnosed with, any of these health conditions?';

  @override
  String get conditionLowIron => 'Low Iron Levels (Anaemia)';

  @override
  String get conditionPcos => 'PCOS / PCOD';

  @override
  String get conditionDiabetes => 'Diabetes / Insulin Resistance';

  @override
  String get conditionEndometriosis => 'Endometriosis';

  @override
  String get conditionAdenomyosis => 'Adenomyosis';

  @override
  String get continueLabel => 'Continue';

  @override
  String get backButtonLabel => 'Back';

  @override
  String progressLabel(int step, int total) {
    return '$step/$total';
  }

  @override
  String get termsPrefix => 'By continuing you are agreeing with\n';

  @override
  String get termsOfUse => 'Terms Of Use';

  @override
  String get termsMiddle => ' and ';

  @override
  String get privacyPolicy => 'Privacy Policy';
}
