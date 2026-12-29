import 'package:flutter/painting.dart';

import 'app_colors.dart';

/// Type scale taken from the Matri Figma file.
///
/// All text uses Poppins, set once on [ThemeData.fontFamily]; these styles
/// only carry size, weight, height and colour.
abstract final class AppTypography {
  static const String poppins = 'Poppins';

  // Intro screens (Poppins) -------------------------------------------------
  /// Figma `heading/28-bold` — "Welcome To Matri".
  static const TextStyle display28 = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    height: 40 / 28,
    color: AppColors.neutral950,
  );

  /// Figma `heading/24-bold` — the login/register screen heading.
  static const TextStyle display24 = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    height: 32 / 24,
    color: AppColors.neutral950,
  );

  /// Figma `Body/14-Regular` on the intro screens (brand coloured).
  static const TextStyle tagline14 = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 20 / 14,
    color: AppColors.brand,
  );

  // Step screens ------------------------------------------------------------
  /// Step headings — 24 / 28 bold.
  static const TextStyle heading24 = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    height: 28 / 24,
    color: AppColors.neutral950,
  );

  /// Step headings — 24 / 28 bold.
  static const TextStyle heading18 = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    height: 24 / 20,
    color: AppColors.neutral950,
  );

  /// Question-step headings (5/7, 6/7, 7/7) — 20 / 24 semibold in Figma.
  static const TextStyle questionTitle20 = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    height: 24 / 20,
    color: AppColors.black,
  );

  /// Supporting copy under a step heading — 14 / 20 regular.
  static const TextStyle subtitle14 = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 20 / 14,
    color: AppColors.neutral600,
  );

  /// Primary / disabled button label — 16 / 19.2 semibold.
  static const TextStyle button16 = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    height: 1.2,
    color: AppColors.onBrand,
  );

  /// Terms footer body — 14 / 24 regular.
  static const TextStyle terms14 = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 24 / 14,
    color: AppColors.black,
  );

  /// Terms footer links — 14 / 24 bold purple.
  static const TextStyle termsLink14 = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w700,
    height: 24 / 14,
    color: AppColors.link,
  );

  /// `Don't recieve the OTP? Resend` — 14 regular, `Resend` in purple.
  static const TextStyle resend14 = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.17,
    color: AppColors.neutral600,
  );

  static const TextStyle resendLink14 = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.17,
    color: AppColors.link,
  );

  /// Field label on About You — 20 / 27 regular.
  static const TextStyle fieldLabel20 = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w400,
    height: 27 / 20,
    color: AppColors.black,
  );

  /// Email label (16 / 20 in Figma).
  static const TextStyle fieldLabel16 = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    height: 20 / 16,
    color: AppColors.black,
  );

  /// Text inside a field — 20 / 27 regular (city, name, date).
  static const TextStyle fieldValue20 = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w400,
    height: 27 / 20,
    color: AppColors.black,
  );

  /// Text inside the email field — 16 / 21 regular.
  static const TextStyle fieldValue16 = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 21 / 16,
    color: AppColors.black,
  );

  /// Text inside the email field — 14 / 21 regular.
  static const TextStyle fieldValue14 = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 21 / 16,
    color: AppColors.black,
  );

  /// Selectable option card label — 16 / 24 regular.
  static const TextStyle optionLabel = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    height: 24 / 16,
    color: AppColors.neutral600,
  );

  /// Progress counter `5/8` — 16 regular at 50% black.
  static const TextStyle progressLabel = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 24 / 16,
    color: AppColors.black,
  );

  /// Digit inside an OTP box.
  static const TextStyle otpDigit = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 27 / 20,
    color: AppColors.neutral950,
  );

  /// `Enter your mobile number` inside the +91 field — 20 / 27 regular.
  static const TextStyle phoneValue = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w400,
    height: 27 / 20,
    color: AppColors.neutral950,
  );
}
