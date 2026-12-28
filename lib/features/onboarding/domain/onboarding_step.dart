/// Step numbers printed in the progress header (`n/7`).
///
/// Welcome and the login/register screen are not part of the seven steps; the
/// numbers below are the ones shown in the Figma frames (4/7 is the period/pain
/// step, which is not built yet).
abstract final class OnboardingSteps {
  static const int total = 7;

  static const int mobileNumber = 1;
  static const int otp = 2;
  static const int aboutYou = 3;
  static const int periodPain = 4;
  static const int symptoms = 5;
  static const int medications = 6;
  static const int conditions = 7;
}
