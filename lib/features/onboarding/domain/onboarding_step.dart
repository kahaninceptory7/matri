/// Step numbers printed in the progress header (`n/8`).
///
/// Welcome and the login/register screen are not part of the eight steps; the
/// numbers below are the ones shown in the Figma frames.
abstract final class OnboardingSteps {
  static const int total = 8;

  static const int mobileNumber = 2;
  static const int otp = 3;
  static const int aboutYou = 5;
  static const int symptoms = 6;
  static const int medications = 7;
  static const int conditions = 8;
}
