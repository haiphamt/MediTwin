import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Refined typography — three-tier contrast hierarchy:
///   Tier 1 (textPrimary  #18243E / w700-w600): headings & strong labels
///   Tier 2 (textBody     #374151 / w400-w500): body copy & descriptions
///   Tier 3 (textSecondary #6B7A99 / w400):     captions, hints, meta info
class AppTypography {
  static const String fontFamily = 'Manrope';

  // ── Named styles ────────────────────────────────────────────────────────────

  /// Page / section heading — deep, confident (+2px)
  static TextStyle get h1 => const TextStyle(
    fontFamily: fontFamily,
    fontSize: 26,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    letterSpacing: -0.6,
    height: 1.25,
  );

  static TextStyle get h2 => const TextStyle(
    fontFamily: fontFamily,
    fontSize: 22,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    letterSpacing: -0.4,
    height: 1.3,
  );

  static TextStyle get h3 => const TextStyle(
    fontFamily: fontFamily,
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    height: 1.4,
  );

  /// Standard body — readable mid-tone, not competing with headings (+2px)
  static TextStyle get body => const TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: AppColors.textBody,
    height: 1.5,
  );

  static TextStyle get bodyBold => const TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    height: 1.5,
  );

  /// Caption / meta — subdued, purely supporting (+2px)
  static TextStyle get caption => const TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
    height: 1.45,
  );

  /// Uppercase micro-label (e.g. section dividers, chip text) (+2px)
  static TextStyle get label => const TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    fontWeight: FontWeight.w600,
    color: AppColors.textSecondary,
    letterSpacing: 0.4,
    height: 1.3,
  );

  /// Button text — slightly tighter tracking (+2px)
  static TextStyle get button => const TextStyle(
    fontFamily: fontFamily,
    fontSize: 17,
    fontWeight: FontWeight.w700,
    color: Colors.white,
    letterSpacing: 0.1,
  );

  // ── TextTheme ────────────────────────────────────────────────────────────────
  static TextTheme get textTheme {
    return TextTheme(
      displayLarge: h1,
      displayMedium: h1.copyWith(fontSize: 24),
      displaySmall: h1.copyWith(fontSize: 22),
      headlineLarge: h2.copyWith(fontSize: 24),
      headlineMedium: h2,
      headlineSmall: h2.copyWith(fontSize: 20),
      titleLarge: h3.copyWith(fontSize: 20),
      titleMedium: const TextStyle(
        fontFamily: fontFamily,
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
        letterSpacing: -0.1,
        height: 1.35,
      ),
      titleSmall: const TextStyle(
        fontFamily: fontFamily,
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
        height: 1.4,
      ),
      bodyLarge: const TextStyle(
        fontFamily: fontFamily,
        fontSize: 18,
        fontWeight: FontWeight.w400,
        color: AppColors.textBody,
        height: 1.55,
      ),
      bodyMedium: body,
      bodySmall: caption,
      labelLarge: const TextStyle(
        fontFamily: fontFamily,
        fontSize: 16,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.1,
      ),
      labelMedium: label,
      labelSmall: const TextStyle(
        fontFamily: fontFamily,
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: AppColors.textSecondary,
        letterSpacing: 0.2,
      ),
    );
  }
}
