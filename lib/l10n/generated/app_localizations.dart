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
  /// **'Matri helps you ease period pain and\nfeel better with personalized care.'**
  String get welcomeTagline;

  /// No description provided for @turnOnNotification.
  ///
  /// In en, this message translates to:
  /// **'Turn on notification'**
  String get turnOnNotification;

  /// No description provided for @anotherTime.
  ///
  /// In en, this message translates to:
  /// **'Another Time'**
  String get anotherTime;

  /// No description provided for @letsGetStartedTitle.
  ///
  /// In en, this message translates to:
  /// **'Let’s get you started'**
  String get letsGetStartedTitle;

  /// No description provided for @letsGetStartedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Login or create an account to get started.'**
  String get letsGetStartedSubtitle;

  /// No description provided for @mobileTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter Mobile Number'**
  String get mobileTitle;

  /// No description provided for @mobileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We will send you a confirmation code'**
  String get mobileSubtitle;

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
  /// **'Enter OTP Verification'**
  String get otpTitle;

  /// No description provided for @otpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We are automatically detecting sms has sent to your mobile number {phoneNumber}'**
  String otpSubtitle(String phoneNumber);

  /// No description provided for @autoFetchingOtp.
  ///
  /// In en, this message translates to:
  /// **'Auto fetching OTP'**
  String get autoFetchingOtp;

  /// No description provided for @otpDigitLabel.
  ///
  /// In en, this message translates to:
  /// **'OTP digit {index} of {total}'**
  String otpDigitLabel(int index, int total);

  /// No description provided for @resendPrompt.
  ///
  /// In en, this message translates to:
  /// **'Don’t receive the OTP? '**
  String get resendPrompt;

  /// No description provided for @resendAction.
  ///
  /// In en, this message translates to:
  /// **'Resend'**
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
  /// **'What Symptoms do you usually experience in period ?'**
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

  /// No description provided for @symptomFatigue.
  ///
  /// In en, this message translates to:
  /// **'Fatigue'**
  String get symptomFatigue;

  /// No description provided for @medicationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Have you used any medications or contraceptives that may affect your period?'**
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

  /// No description provided for @medicationCopperT.
  ///
  /// In en, this message translates to:
  /// **'Copper-T / IUD'**
  String get medicationCopperT;

  /// No description provided for @medicationPeriodDelayPills.
  ///
  /// In en, this message translates to:
  /// **'Period Delay Pills'**
  String get medicationPeriodDelayPills;

  /// No description provided for @conditionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Do you currently have, or have you previously been diagnosed with, any of these health conditions?'**
  String get conditionsTitle;

  /// No description provided for @conditionLowIron.
  ///
  /// In en, this message translates to:
  /// **'Low Iron Levels (Anaemia)'**
  String get conditionLowIron;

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

  /// No description provided for @conditionEndometriosis.
  ///
  /// In en, this message translates to:
  /// **'Endometriosis'**
  String get conditionEndometriosis;

  /// No description provided for @conditionAdenomyosis.
  ///
  /// In en, this message translates to:
  /// **'Adenomyosis'**
  String get conditionAdenomyosis;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @backButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get backButtonLabel;

  /// No description provided for @progressLabel.
  ///
  /// In en, this message translates to:
  /// **'{step}/{total}'**
  String progressLabel(int step, int total);

  /// No description provided for @termsPrefix.
  ///
  /// In en, this message translates to:
  /// **'By continuing you are agreeing with\n'**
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
