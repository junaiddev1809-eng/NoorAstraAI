import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Local styles only — no runtime Google Fonts download (prevents white-screen hangs).
abstract final class AppTypography {
  static const _serif = 'serif';
  static const _sans = 'sans-serif';
  static const _mono = 'monospace';

  static TextStyle get displayLg => const TextStyle(
        fontFamily: _serif,
        fontSize: 36,
        fontWeight: FontWeight.w600,
        height: 42 / 36,
        letterSpacing: -0.5,
        color: AppColors.onSurface,
      );

  static TextStyle get displayLgMobile => const TextStyle(
        fontFamily: _serif,
        fontSize: 28,
        fontWeight: FontWeight.w600,
        height: 34 / 28,
        letterSpacing: -0.4,
        color: AppColors.onSurface,
      );

  static TextStyle get headlineLg => const TextStyle(
        fontFamily: _serif,
        fontSize: 26,
        fontWeight: FontWeight.w600,
        height: 32 / 26,
        letterSpacing: -0.3,
        color: AppColors.onSurface,
      );

  static TextStyle get headlineMd => const TextStyle(
        fontFamily: _serif,
        fontSize: 22,
        fontWeight: FontWeight.w600,
        height: 28 / 22,
        letterSpacing: -0.2,
        color: AppColors.onSurface,
      );

  static TextStyle get titleLg => const TextStyle(
        fontFamily: _sans,
        fontSize: 18,
        fontWeight: FontWeight.w600,
        height: 24 / 18,
        letterSpacing: -0.1,
        color: AppColors.onSurface,
      );

  static TextStyle get titleMd => const TextStyle(
        fontFamily: _sans,
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 22 / 16,
        color: AppColors.onSurface,
      );

  static TextStyle get bodyLg => const TextStyle(
        fontFamily: _sans,
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 24 / 16,
        color: AppColors.onSurface,
      );

  static TextStyle get bodyMd => const TextStyle(
        fontFamily: _sans,
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 21 / 14,
        letterSpacing: 0.1,
        color: AppColors.onSurface,
      );

  static TextStyle get labelLg => const TextStyle(
        fontFamily: _sans,
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 20 / 14,
        letterSpacing: 0.1,
        color: AppColors.onSurface,
      );

  static TextStyle get labelMd => const TextStyle(
        fontFamily: _sans,
        fontSize: 12,
        fontWeight: FontWeight.w600,
        height: 16 / 12,
        letterSpacing: 0.3,
        color: AppColors.onSurface,
      );

  static TextStyle get labelSm => const TextStyle(
        fontFamily: _sans,
        fontSize: 11,
        fontWeight: FontWeight.w500,
        height: 14 / 11,
        letterSpacing: 0.4,
        color: AppColors.onSurface,
      );

  static TextStyle get monoSm => const TextStyle(
        fontFamily: _mono,
        fontSize: 12,
        fontWeight: FontWeight.w500,
        height: 16 / 12,
        letterSpacing: 0.2,
        color: AppColors.onSurface,
        fontFeatures: [FontFeature.tabularFigures()],
      );
}
