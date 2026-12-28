import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Type scale from Figma: Poppins with a 145% line height.
class AppText {
  const AppText._();

  static const String fontFamily = 'Poppins';

  static const TextStyle _base = TextStyle(
    fontFamily: fontFamily,
    height: 1.45,
    letterSpacing: 0,
    color: AppColors.navy,
  );

  static final TextStyle display =
      _base.copyWith(fontSize: 30, fontWeight: FontWeight.w600);
  static final TextStyle pageTitle =
      _base.copyWith(fontSize: 25, fontWeight: FontWeight.w600);
  static final TextStyle cardTitle =
      _base.copyWith(fontSize: 19, fontWeight: FontWeight.w600);
  static final TextStyle section =
      _base.copyWith(fontSize: 17, fontWeight: FontWeight.w600);
  static final TextStyle itemTitle =
      _base.copyWith(fontSize: 16, fontWeight: FontWeight.w600);
  static final TextStyle button =
      _base.copyWith(fontSize: 14, fontWeight: FontWeight.w600);
  static final TextStyle input = _base.copyWith(fontSize: 14);
  static final TextStyle body =
      _base.copyWith(fontSize: 13, color: AppColors.mutedText);
  static final TextStyle small =
      _base.copyWith(fontSize: 12, color: AppColors.mutedText);
  static final TextStyle label =
      _base.copyWith(fontSize: 12, fontWeight: FontWeight.w500);
  static final TextStyle badge =
      _base.copyWith(fontSize: 11, fontWeight: FontWeight.w500);
}

/// Spacing and corner radii measured from the Figma frames.
class AppSizes {
  const AppSizes._();

  static const double pagePadding = 20;
  static const double gap = 14;
  static const double cardPadding = 16;
  static const double cardRadius = 16;
  static const double buttonRadius = 14;
  static const double inputRadius = 16;
  static const double badgeRadius = 8;
  static const double controlHeight = 48;
}

class AppTheme {
  const AppTheme._();

  static ThemeData get light {
    const scheme = ColorScheme.light(
      primary: AppColors.orange,
      onPrimary: AppColors.navy,
      primaryContainer: AppColors.peach,
      onPrimaryContainer: AppColors.navy,
      secondary: AppColors.navy,
      onSecondary: AppColors.white,
      secondaryContainer: AppColors.peach,
      onSecondaryContainer: AppColors.navy,
      tertiary: AppColors.lightBlue,
      onTertiary: AppColors.navy,
      tertiaryContainer: AppColors.lightBlue,
      onTertiaryContainer: AppColors.navy,
      surface: AppColors.white,
      onSurface: AppColors.navy,
      onSurfaceVariant: AppColors.mutedText,
      surfaceContainerHigh: AppColors.white,
      surfaceContainerHighest: AppColors.cream,
      surfaceTint: Colors.transparent,
      outline: AppColors.inputBorder,
      outlineVariant: AppColors.divider,
      error: AppColors.missed,
      onError: AppColors.white,
    );
    return ThemeData(
      useMaterial3: true,
      fontFamily: AppText.fontFamily,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.cream,
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.navy,
          textStyle: AppText.button,
        ),
      ),
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: AppColors.orange,
        selectionColor: AppColors.peach,
        selectionHandleColor: AppColors.orange,
      ),
    );
  }
}
