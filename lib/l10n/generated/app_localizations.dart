import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Matri'**
  String get appTitle;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome To Matri'**
  String get welcomeTitle;

  /// No description provided for @welcomeTagline.
  ///
  /// In en, this message translates to:
  /// **'Matri helps you ease period pain and feel better with personalized care.'**
  String get welcomeTagline;

  /// No description provided for @letsGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Let’s Get Started'**
  String get letsGetStarted;

  /// No description provided for @loginRegisterTitle.
  ///
  /// In en, this message translates to:
  /// **'Let’s get you started'**
  String get loginRegisterTitle;

  /// No description provided for @loginRegisterSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Login or create an account to get started.'**
  String get loginRegisterSubtitle;

  /// No description provided for @mobileTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your Mobile Number'**
  String get mobileTitle;

  /// No description provided for @mobileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We will send you a confirmation code'**
  String get mobileSubtitle;

  /// No description provided for @havingTrouble.
  ///
  /// In en, this message translates to:
  /// **'Having trouble? '**
  String get havingTrouble;

  /// No description provided for @getHelp.
  ///
  /// In en, this message translates to:
  /// **'Get Help'**
  String get getHelp;

  /// No description provided for @mobileNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get mobileNumberLabel;

  /// No description provided for @countryPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Select country'**
  String get countryPickerTitle;

  /// No description provided for @countryPickerSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search country'**
  String get countryPickerSearchHint;

  /// No description provided for @verify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get verify;

  /// No description provided for @otpTitle.
  ///
  /// In en, this message translates to:
  /// **'OTP Verification'**
  String get otpTitle;

  /// No description provided for @otpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter OTP Recevied on {phoneNumber}'**
  String otpSubtitle(String phoneNumber);

  /// No description provided for @editPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Edit mobile number'**
  String get editPhoneNumber;

  /// No description provided for @otpDigitLabel.
  ///
  /// In en, this message translates to:
  /// **'OTP digit {index} of {total}'**
  String otpDigitLabel(int index, int total);

  /// No description provided for @resendPrompt.
  ///
  /// In en, this message translates to:
  /// **'Didn’t get the code? '**
  String get resendPrompt;

  /// No description provided for @resendAction.
  ///
  /// In en, this message translates to:
  /// **'Resend Code'**
  String get resendAction;

  /// No description provided for @aboutYouTitle.
  ///
  /// In en, this message translates to:
  /// **'About You'**
  String get aboutYouTitle;

  /// No description provided for @aboutYouSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Let’s get to know you better.'**
  String get aboutYouSubtitle;

  /// No description provided for @emailAddress.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get emailAddress;

  /// No description provided for @emailHint.
  ///
  /// In en, this message translates to:
  /// **'Enter Email Address'**
  String get emailHint;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullName;

  /// No description provided for @fullNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter Your Name'**
  String get fullNameHint;

  /// No description provided for @dateOfBirth.
  ///
  /// In en, this message translates to:
  /// **'Date of Birth'**
  String get dateOfBirth;

  /// No description provided for @dateOfBirthHint.
  ///
  /// In en, this message translates to:
  /// **'DD/MM/YYYY'**
  String get dateOfBirthHint;

  /// No description provided for @height.
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get height;

  /// No description provided for @heightPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'ft  in'**
  String get heightPlaceholder;

  /// No description provided for @weight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get weight;

  /// No description provided for @weightPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'lb'**
  String get weightPlaceholder;

  /// No description provided for @location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// No description provided for @cityHint.
  ///
  /// In en, this message translates to:
  /// **'Select your city'**
  String get cityHint;

  /// No description provided for @cityPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Select your city'**
  String get cityPickerTitle;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @symptomsTitle.
  ///
  /// In en, this message translates to:
  /// **'What symptoms do you usually experience during your period?'**
  String get symptomsTitle;

  /// No description provided for @symptomCramps.
  ///
  /// In en, this message translates to:
  /// **'Cramps'**
  String get symptomCramps;

  /// No description provided for @symptomBackPain.
  ///
  /// In en, this message translates to:
  /// **'Back pain'**
  String get symptomBackPain;

  /// No description provided for @symptomMoodSwings.
  ///
  /// In en, this message translates to:
  /// **'Mood swings'**
  String get symptomMoodSwings;

  /// No description provided for @symptomBloating.
  ///
  /// In en, this message translates to:
  /// **'Bloating'**
  String get symptomBloating;

  /// No description provided for @optionOthers.
  ///
  /// In en, this message translates to:
  /// **'Others'**
  String get optionOthers;

  /// No description provided for @medicationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Have you taken any medication that could affect your cycle?'**
  String get medicationsTitle;

  /// No description provided for @medicationEmergencyPills.
  ///
  /// In en, this message translates to:
  /// **'Emergency Pills'**
  String get medicationEmergencyPills;

  /// No description provided for @medicationPcosMedication.
  ///
  /// In en, this message translates to:
  /// **'PCOS Medication'**
  String get medicationPcosMedication;

  /// No description provided for @medicationFertilityMedicines.
  ///
  /// In en, this message translates to:
  /// **'Fertility Medicines'**
  String get medicationFertilityMedicines;

  /// No description provided for @medicationHormonalOralInjections.
  ///
  /// In en, this message translates to:
  /// **'Hormonal Oral / Injections'**
  String get medicationHormonalOralInjections;

  /// No description provided for @periodPainTitle.
  ///
  /// In en, this message translates to:
  /// **'What are your periods usually like?'**
  String get periodPainTitle;

  /// No description provided for @periodDateLabel.
  ///
  /// In en, this message translates to:
  /// **'When do you usually get your period?'**
  String get periodDateLabel;

  /// No description provided for @crampsDateLabel.
  ///
  /// In en, this message translates to:
  /// **'When do you usually get cramps?'**
  String get crampsDateLabel;

  /// No description provided for @startDate.
  ///
  /// In en, this message translates to:
  /// **'Start Date'**
  String get startDate;

  /// No description provided for @endDate.
  ///
  /// In en, this message translates to:
  /// **'End Date'**
  String get endDate;

  /// No description provided for @flowLevel.
  ///
  /// In en, this message translates to:
  /// **'Flow level'**
  String get flowLevel;

  /// No description provided for @painIntensity.
  ///
  /// In en, this message translates to:
  /// **'Pain Intensity'**
  String get painIntensity;

  /// No description provided for @levelLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get levelLow;

  /// No description provided for @levelMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get levelMedium;

  /// No description provided for @levelHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get levelHigh;

  /// No description provided for @levelSevere.
  ///
  /// In en, this message translates to:
  /// **'Severe'**
  String get levelSevere;

  /// No description provided for @flowVeryLight.
  ///
  /// In en, this message translates to:
  /// **'Very Light'**
  String get flowVeryLight;

  /// No description provided for @flowLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get flowLight;

  /// No description provided for @flowMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get flowMedium;

  /// No description provided for @flowHeavy.
  ///
  /// In en, this message translates to:
  /// **'Heavy'**
  String get flowHeavy;

  /// No description provided for @flowVeryHeavy.
  ///
  /// In en, this message translates to:
  /// **'Very Heavy'**
  String get flowVeryHeavy;

  /// No description provided for @painVeryMild.
  ///
  /// In en, this message translates to:
  /// **'Very Mild'**
  String get painVeryMild;

  /// No description provided for @painMild.
  ///
  /// In en, this message translates to:
  /// **'Mild'**
  String get painMild;

  /// No description provided for @painModerate.
  ///
  /// In en, this message translates to:
  /// **'Moderate'**
  String get painModerate;

  /// No description provided for @painSevere.
  ///
  /// In en, this message translates to:
  /// **'Severe'**
  String get painSevere;

  /// No description provided for @painVerySevere.
  ///
  /// In en, this message translates to:
  /// **'Very Severe'**
  String get painVerySevere;

  /// No description provided for @periodPainNote.
  ///
  /// In en, this message translates to:
  /// **'Don\'t worry if you\'re not sure - this can be updated anytime.'**
  String get periodPainNote;

  /// No description provided for @conditionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Have you been diagnosed with any of these conditions?'**
  String get conditionsTitle;

  /// No description provided for @conditionThyroid.
  ///
  /// In en, this message translates to:
  /// **'Thyroid'**
  String get conditionThyroid;

  /// No description provided for @conditionPcos.
  ///
  /// In en, this message translates to:
  /// **'PCOS / PCOD'**
  String get conditionPcos;

  /// No description provided for @conditionDiabetes.
  ///
  /// In en, this message translates to:
  /// **'Diabetes / Insulin Resistance'**
  String get conditionDiabetes;

  /// No description provided for @conditionLowIron.
  ///
  /// In en, this message translates to:
  /// **'Low Iron Levels (Anaemia)'**
  String get conditionLowIron;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @skipLabel.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skipLabel;

  /// No description provided for @backButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get backButtonLabel;

  /// No description provided for @okLabel.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get okLabel;

  /// No description provided for @cancelLabel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelLabel;

  /// No description provided for @progressLabel.
  ///
  /// In en, this message translates to:
  /// **'{step}/{total}'**
  String progressLabel(int step, int total);

  /// No description provided for @termsPrefix.
  ///
  /// In en, this message translates to:
  /// **'By continuing you are agree with\n'**
  String get termsPrefix;

  /// No description provided for @termsOfUse.
  ///
  /// In en, this message translates to:
  /// **'Terms Of Use'**
  String get termsOfUse;

  /// No description provided for @termsMiddle.
  ///
  /// In en, this message translates to:
  /// **' and '**
  String get termsMiddle;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
