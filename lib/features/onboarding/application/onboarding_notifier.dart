import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'onboarding_state.dart';

/// Single notifier for the whole onboarding flow: current step, the three
/// multi-select answers and the About You fields.
class OnboardingNotifier extends Notifier<OnboardingState> {
  @override
  OnboardingState build() => const OnboardingState();

  void setStep(int step) {
    if (state.step == step) return;
    state = state.copyWith(step: step);
  }

  void toggleSymptom(String id) =>
      state = state.copyWith(symptoms: _toggled(state.symptoms, id));

  void toggleMedication(String id) =>
      state = state.copyWith(medications: _toggled(state.medications, id));

  void toggleCondition(String id) =>
      state = state.copyWith(conditions: _toggled(state.conditions, id));

  void setEmail(String value) => state = state.copyWith(email: value);

  void setFullName(String value) => state = state.copyWith(fullName: value);

  void setDateOfBirth(String value) =>
      state = state.copyWith(dateOfBirth: value);

  void setHeight(String value) => state = state.copyWith(height: value);

  void setWeight(String value) => state = state.copyWith(weight: value);

  void setPeriodDateRange(String start, String end) =>
      state = state.copyWith(periodStartDate: start, periodEndDate: end);

  void setCrampsDateRange(String start, String end) =>
      state = state.copyWith(crampsStartDate: start, crampsEndDate: end);

  void setCity(String value) => state = state.copyWith(city: value);

  void setCountryCode(String value) =>
      state = state.copyWith(countryCode: value);

  void setCountryDialCode(String value) =>
      state = state.copyWith(countryDialCode: value);

  void setPhoneNumber(String value) =>
      state = state.copyWith(phoneNumber: value);

  /// Records that the OTP countdown has been shown at least once so it is not
  /// restarted merely by navigating back to the OTP screen.
  void markOtpAutoFetchShown() =>
      state = state.copyWith(otpAutoFetchShown: true);

  static Set<String> _toggled(Set<String> current, String id) {
    final Set<String> next = Set<String>.of(current);
    if (!next.remove(id)) next.add(id);
    return next;
  }
}

final NotifierProvider<OnboardingNotifier, OnboardingState> onboardingProvider =
    NotifierProvider<OnboardingNotifier, OnboardingState>(
  OnboardingNotifier.new,
);
