import 'package:meta/meta.dart';

/// Everything the onboarding flow collects before the home screen exists.
@immutable
class OnboardingState {
  const OnboardingState({
    this.step = 0,
    this.symptoms = const <String>{},
    this.medications = const <String>{},
    this.conditions = const <String>{},
    this.email = '',
    this.fullName = '',
    this.dateOfBirth = '',
    this.height = '',
    this.weight = '',
    this.periodStartDate = '',
    this.periodEndDate = '',
    this.crampsStartDate = '',
    this.crampsEndDate = '',
    this.city = '',
    this.countryCode = 'IN',
    this.countryDialCode = '+91',
    this.phoneNumber = '',
    this.otpAutoFetchShown = false,
  });

  /// Current step number from [OnboardingSteps] (0 outside the seven steps).
  final int step;

  final Set<String> symptoms;
  final Set<String> medications;
  final Set<String> conditions;

  final String email;
  final String fullName;
  final String dateOfBirth;
  final String height;
  final String weight;
  final String periodStartDate;
  final String periodEndDate;
  final String crampsStartDate;
  final String crampsEndDate;
  final String city;

  /// ISO code of the country selected on the phone number screen.
  final String countryCode;

  /// Dial code and number entered on the phone number screen.
  final String countryDialCode;
  final String phoneNumber;

  /// Whether the OTP auto-fetch countdown has already been shown once.
  ///
  /// Kept in the session state so leaving and returning to the OTP screen
  /// does not restart the countdown without an explicit Resend.
  final bool otpAutoFetchShown;

  bool get hasSymptoms => symptoms.isNotEmpty;
  bool get hasMedications => medications.isNotEmpty;
  bool get hasConditions => conditions.isNotEmpty;

  OnboardingState copyWith({
    int? step,
    Set<String>? symptoms,
    Set<String>? medications,
    Set<String>? conditions,
    String? email,
    String? fullName,
    String? dateOfBirth,
    String? height,
    String? weight,
    String? periodStartDate,
    String? periodEndDate,
    String? crampsStartDate,
    String? crampsEndDate,
    String? city,
    String? countryCode,
    String? countryDialCode,
    String? phoneNumber,
    bool? otpAutoFetchShown,
  }) {
    return OnboardingState(
      step: step ?? this.step,
      symptoms: symptoms ?? this.symptoms,
      medications: medications ?? this.medications,
      conditions: conditions ?? this.conditions,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      height: height ?? this.height,
      weight: weight ?? this.weight,
      periodStartDate: periodStartDate ?? this.periodStartDate,
      periodEndDate: periodEndDate ?? this.periodEndDate,
      crampsStartDate: crampsStartDate ?? this.crampsStartDate,
      crampsEndDate: crampsEndDate ?? this.crampsEndDate,
      city: city ?? this.city,
      countryCode: countryCode ?? this.countryCode,
      countryDialCode: countryDialCode ?? this.countryDialCode,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      otpAutoFetchShown: otpAutoFetchShown ?? this.otpAutoFetchShown,
    );
  }
}
