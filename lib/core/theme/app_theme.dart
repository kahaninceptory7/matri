import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_typography.dart';

/// Single source of truth for the app theme, built from the Figma tokens.
abstract final class AppTheme {
  static ThemeData get light {
    const ColorScheme scheme = ColorScheme.light(
      primary: AppColors.brand,
      onPrimary: AppColors.onBrand,
      secondary: AppColors.lavender200,
      onSecondary: AppColors.neutral950,
      surface: AppColors.white,
      onSurface: AppColors.neutral950,
      error: AppColors.error,
      onError: AppColors.white,
      outline: AppColors.neutral500,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.transparent,
      fontFamily: AppTypography.poppins,
      textTheme: const TextTheme(
        headlineMedium: AppTypography.heading24,
        bodyMedium: AppTypography.subtitle14,
        bodySmall: AppTypography.resend14,
        labelLarge: AppTypography.button16,
      ),
      datePickerTheme: const DatePickerThemeData(
        backgroundColor: AppColors.white,
        headerBackgroundColor: AppColors.brand,
        headerForegroundColor: AppColors.onBrand,
        rangePickerBackgroundColor: AppColors.white,
        rangePickerHeaderBackgroundColor: AppColors.brand,
        rangePickerHeaderForegroundColor: AppColors.onBrand,
        rangeSelectionBackgroundColor: AppColors.lavender100,
      ),
    );
  }
}
