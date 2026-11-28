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

  // Ambient background glows from Figma node `103:572` ----------------------
  // The SVG ellipse fills are #FD587A @ 24% and #C294EC @ 44%, each inside a
  // group with 80% opacity, so the effective alphas are baked in here.
  static const Color glowPink = Color(0x31FD587A);
  static const Color glowLavender = Color(0x5AC294EC);
  static const Color glowBlush = Color(0xFFFDF9F9);

  // Disabled primary button gradient (Figma `Rectangle 76`).
  static const Color disabledStart = Color(0xFFB7B0B7);
  static const Color disabledEnd = Color(0xFF9B9B9B);
  static const Color onDisabled = Color(0xFFF2EEF2);

  // Feedback -----------------------------------------------------------------
  static const Color error = Color(0xFFB3261E);
}
