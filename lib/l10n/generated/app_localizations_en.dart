import 'app_localizations.dart';

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Matri';

  @override
  String get welcomeTitle => 'Welcome To Matri';

  @override
  String get welcomeTagline => 'Matri helps you ease period pain and feel better with personalized care.';

  @override
  String get letsGetStarted => 'Let’s Get Started';

  @override
  String get loginRegisterTitle => 'Let’s get you started';

  @override
  String get loginRegisterSubtitle => 'Login or create an account to get started.';

  @override
  String get mobileTitle => 'Enter your Mobile Number';

  @override
  String get mobileSubtitle => 'We will send you a confirmation code';

  @override
  String get havingTrouble => 'Having trouble? ';

  @override
  String get getHelp => 'Get Help';

  @override
  String get mobileNumberLabel => 'Mobile number';

  @override
  String get countryPickerTitle => 'Select country';

  @override
  String get countryPickerSearchHint => 'Search country';

  @override
  String get verify => 'Verify';

  @override
  String get otpTitle => 'OTP Verification';

  @override
  String otpSubtitle(String phoneNumber) {
    return 'Enter OTP Recevied on $phoneNumber';
  }

  @override
  String get editPhoneNumber => 'Edit mobile number';

  @override
  String otpDigitLabel(int index, int total) {
    return 'OTP digit $index of $total';
  }

  @override
  String get resendPrompt => 'Didn’t get the code? ';

  @override
  String get resendAction => 'Resend Code';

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
  String get height => 'Height';

  @override
  String get heightPlaceholder => 'ft  in';

  @override
  String get weight => 'Weight';

  @override
  String get weightPlaceholder => 'lb';

  @override
  String get location => 'Location';

  @override
  String get cityHint => 'Select your city';

  @override
  String get cityPickerTitle => 'Select your city';

  @override
  String get next => 'Next';

  @override
  String get symptomsTitle => 'What symptoms do you usually experience during your period?';

  @override
  String get symptomCramps => 'Cramps';

  @override
  String get symptomBackPain => 'Back pain';

  @override
  String get symptomMoodSwings => 'Mood swings';

  @override
  String get symptomBloating => 'Bloating';

  @override
  String get optionOthers => 'Others';

  @override
  String get medicationsTitle => 'Have you taken any medication that could affect your cycle?';

  @override
  String get medicationEmergencyPills => 'Emergency Pills';

  @override
  String get medicationPcosMedication => 'PCOS Medication';

  @override
  String get medicationFertilityMedicines => 'Fertility Medicines';

  @override
  String get medicationHormonalOralInjections => 'Hormonal Oral / Injections';

  @override
  String get periodPainTitle => 'What are your periods usually like?';

  @override
  String get periodDateLabel => 'When do you usually get your period?';

  @override
  String get crampsDateLabel => 'When do you usually get cramps?';

  @override
  String get startDate => 'Start Date';

  @override
  String get endDate => 'End Date';

  @override
  String get flowLevel => 'Flow level';

  @override
  String get painIntensity => 'Pain Intensity';

  @override
  String get levelLow => 'Low';

  @override
  String get levelMedium => 'Medium';

  @override
  String get levelHigh => 'High';

  @override
  String get levelSevere => 'Severe';

  @override
  String get flowVeryLight => 'Very Light';

  @override
  String get flowLight => 'Light';

  @override
  String get flowMedium => 'Medium';

  @override
  String get flowHeavy => 'Heavy';

  @override
  String get flowVeryHeavy => 'Very Heavy';

  @override
  String get painVeryMild => 'Very Mild';

  @override
  String get painMild => 'Mild';

  @override
  String get painModerate => 'Moderate';

  @override
  String get painSevere => 'Severe';

  @override
  String get painVerySevere => 'Very Severe';

  @override
  String get periodPainNote => 'Don\'t worry if you\'re not sure - this can be updated anytime.';

  @override
  String get conditionsTitle => 'Have you been diagnosed with any of these conditions?';

  @override
  String get conditionThyroid => 'Thyroid';

  @override
  String get conditionPcos => 'PCOS / PCOD';

  @override
  String get conditionDiabetes => 'Diabetes / Insulin Resistance';

  @override
  String get conditionLowIron => 'Low Iron Levels (Anaemia)';

  @override
  String get continueLabel => 'Continue';

  @override
  String get skipLabel => 'Skip';

  @override
  String get backButtonLabel => 'Back';

  @override
  String get okLabel => 'OK';

  @override
  String get cancelLabel => 'Cancel';

  @override
  String progressLabel(int step, int total) {
    return '$step/$total';
  }

  @override
  String get termsPrefix => 'By continuing you are agree with\n';

  @override
  String get termsOfUse => 'Terms Of Use';

  @override
  String get termsMiddle => ' and ';

  @override
  String get privacyPolicy => 'Privacy Policy';
}
