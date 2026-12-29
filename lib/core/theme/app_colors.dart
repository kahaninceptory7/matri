import 'package:flutter/painting.dart';

/// Colour tokens read from the Matri Figma file (`Matri App Design`).
///
/// Screens must never use raw [Color] literals; take colours from here so a
/// single edit keeps the whole onboarding flow in sync with the design.
abstract final class AppColors {
  // Neutrals -----------------------------------------------------------------
  static const Color white = Color(0xFFFFFFFF);
  static const Color neutral950 = Color(0xFF121212);
  static const Color neutral900 = Color(0xFF2D2D2D);
  static const Color neutral600 = Color(0xFF6D6D6D);
  static const Color neutral500 = Color(0xFFBDBDBD);
  static const Color black = Color(0xFF000000);
  static const Color transparent = Color(0x00000000);

  // Placeholder / helper text (Rgba(0, 0, 0, 0.60) and 0.50 in Figma).
  static const Color placeholder = Color(0x99000000);
  static const Color hint = Color(0x80000000);

  // Brand --------------------------------------------------------------------
  /// Primary button / logo purple (`#6A4F92`).
  static const Color brand = Color(0xFF6A4F92);
  static const Color brandPressed = Color(0xFF5A4279);
  static const Color onBrand = Color(0xFFFDF9F9);

  /// Purple used for text links (`Terms Of Use`, `Privacy Policy`, `Resend`).
  static const Color link = Color(0xFF6A009F);

  /// Border used by the Full Name / Date of Birth fields (`#B783BC`).
  static const Color fieldOutlineAccent = Color(0xFFB783BC);

  // Lavender scale -----------------------------------------------------------
  /// Progress bar track, OTP box fill (`#D3BCEC` / `#E9E1FD`).
  static const Color lavender100 = Color(0xFFE9E1FD);
  static const Color lavender200 = Color(0xFFD3BCEC);

  /// Option-card icon disc background (`#EADDF8` in the Figma question steps).
  static const Color lavenderSurface = Color(0xFFEADDF8);

  /// Card border in the question screens.
  static const Color optionBorder = Color(0xFFDCC6F2);

  /// Selected option card in the questionnaire steps.
  static const Color optionSelectedBorder = Color(0xFFC0A3E8);

  /// About You card fill and thin border (`468:3758`).
  static const Color surfaceLavender = Color(0xFFF7F0FC);
  static const Color surfaceBorder = Color(0xFFE4E2E6);

  /// Period / pain level card fill and border (`468:4104`).
  static const Color levelCardSurface = Color(0xFFF3EAFB);
  static const Color levelCardBorder = Color(0xFFE4D6F3);

  /// Period date card fill (`#C294EC` at 32% in Figma `468:4106`).
  static const Color dateCardSurface = Color(0x52C294EC);

  /// Flow level card fill (`#F2E7FA` in Figma `468:4133`).
  static const Color flowCardSurface = Color(0xFFF2E7FA);

  /// Period/pain Continue button fill (`#DDCAF0` in Figma `468:4113`).
  static const Color continueButtonSurface = Color(0xFFDDCAF0);

  /// `Start Date` / `End Date` placeholder text (black at 80% in Figma).
  static const Color dateValueHint = Color(0xCC000000);

  /// `Flow level` label (`#615E64` in Figma `468:4163`).
  static const Color flowLevelLabel = Color(0xFF615E64);

  // Disabled primary button gradient (Figma `Rectangle 76`).
  static const Color disabledStart = Color(0xFFB7B0B7);
  static const Color disabledEnd = Color(0xFF9B9B9B);
  static const Color onDisabled = Color(0xFFF2EEF2);

  // Feedback -----------------------------------------------------------------
  static const Color error = Color(0xFFB3261E);
}
