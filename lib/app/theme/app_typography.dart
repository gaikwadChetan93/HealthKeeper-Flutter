import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Manrope typography system unified across Splash, Onboarding, and the app.
///
/// Prioritises clarity, generous line-height, and tabular figures for health
/// measurements so older adults and non-technical users can read effortlessly.
class AppTypography {
  AppTypography._();

  static TextStyle _m({
    required double size,
    required FontWeight weight,
    double? height,
    double letterSpacing = 0,
    Color? color,
    bool tabularFigures = false,
  }) {
    return GoogleFonts.manrope(
      fontSize: size,
      fontWeight: weight,
      height: height,
      letterSpacing: letterSpacing,
      color: color,
      fontFeatures:
          tabularFigures ? const [FontFeature.tabularFigures()] : null,
    );
  }

  // ---------------------------------------------------------------------
  // Material TextTheme (generic widget defaults)
  // ---------------------------------------------------------------------

  static TextTheme get textTheme => TextTheme(
        displayLarge: _m(
          size: 42,
          weight: FontWeight.w800,
          height: 1.05,
          letterSpacing: -1.2,
          tabularFigures: true,
        ),
        displayMedium: _m(
          size: 32,
          weight: FontWeight.w800,
          height: 1.15,
          letterSpacing: -0.8,
        ),
        displaySmall: _m(
          size: 28,
          weight: FontWeight.w800,
          height: 1.2,
          letterSpacing: -0.6,
        ),
        headlineLarge: _m(
          size: 25,
          weight: FontWeight.w800,
          height: 1.22,
          letterSpacing: -0.5,
        ),
        headlineMedium: _m(
          size: 22,
          weight: FontWeight.w800,
          height: 1.25,
          letterSpacing: -0.4,
        ),
        headlineSmall: _m(
          size: 20,
          weight: FontWeight.w800,
          height: 1.28,
          letterSpacing: -0.3,
        ),
        titleLarge: _m(
          size: 18,
          weight: FontWeight.w700,
          height: 1.25,
          letterSpacing: -0.2,
        ),
        titleMedium: _m(
          size: 16,
          weight: FontWeight.w700,
          height: 1.3,
          letterSpacing: -0.1,
        ),
        titleSmall: _m(
          size: 14,
          weight: FontWeight.w700,
          height: 1.32,
        ),
        bodyLarge: _m(
          size: 15,
          weight: FontWeight.w500,
          height: 1.55,
        ),
        bodyMedium: _m(
          size: 14,
          weight: FontWeight.w500,
          height: 1.5,
        ),
        bodySmall: _m(
          size: 12.5,
          weight: FontWeight.w500,
          height: 1.45,
        ),
        labelLarge: _m(
          size: 14,
          weight: FontWeight.w700,
          height: 1.2,
        ),
        labelMedium: _m(
          size: 12.5,
          weight: FontWeight.w600,
          height: 1.3,
        ),
        labelSmall: _m(
          size: 11,
          weight: FontWeight.w700,
          height: 1.2,
          letterSpacing: 0.2,
        ),
      );

  // ---------------------------------------------------------------------
  // Named Clinical UI Styles
  // ---------------------------------------------------------------------

  /// Uppercase kicker label, e.g. "ACTIVE MEMBER", "STEP 1 OF 3".
  static TextStyle get eyebrow => _m(
        size: 10.5,
        weight: FontWeight.w700,
        height: 1.1,
        letterSpacing: 0.9,
        color: AppColors.textMuted,
      );

  /// High-contrast uppercase field label in forms.
  static TextStyle get fieldLabel => _m(
        size: 11.5,
        weight: FontWeight.w700,
        height: 1.15,
        letterSpacing: 0.6,
        color: AppColors.textMuted5,
      );

  /// Hero greeting on Home Dashboard.
  static TextStyle get heroTitle => _m(
        size: 25,
        weight: FontWeight.w800,
        height: 1.22,
        letterSpacing: -0.5,
        color: AppColors.ink,
      );

  /// Top-level tab screen title.
  static TextStyle get screenTitle => _m(
        size: 24,
        weight: FontWeight.w800,
        height: 1.2,
        letterSpacing: -0.45,
        color: AppColors.ink,
      );

  /// Detail and pushed screen title.
  static TextStyle get detailTitle => _m(
        size: 19,
        weight: FontWeight.w800,
        height: 1.25,
        letterSpacing: -0.25,
        color: AppColors.ink,
      );

  /// Section header within a screen.
  static TextStyle get sectionTitle => _m(
        size: 15.5,
        weight: FontWeight.w700,
        height: 1.3,
        letterSpacing: -0.15,
        color: AppColors.ink,
      );

  /// Card / list-tile primary title.
  static TextStyle get cardTitle => _m(
        size: 14.5,
        weight: FontWeight.w600,
        height: 1.35,
        color: AppColors.ink,
      );

  /// Primary readable body copy.
  static TextStyle get body => _m(
        size: 14,
        weight: FontWeight.w500,
        height: 1.55,
        color: AppColors.textMuted4,
      );

  /// Secondary supporting description.
  static TextStyle get bodySecondary => _m(
        size: 12.5,
        weight: FontWeight.w500,
        height: 1.5,
        color: AppColors.textMuted3,
      );

  /// Caption / meta text (dates, counts, sub-labels).
  static TextStyle get caption => _m(
        size: 12,
        weight: FontWeight.w500,
        height: 1.4,
        color: AppColors.textMuted,
      );

  /// Smallest caption, e.g. chart axis ticks and audit timestamps.
  static TextStyle get captionSmall => _m(
        size: 11,
        weight: FontWeight.w600,
        height: 1.25,
        color: AppColors.textMuted,
      );

  /// Button / CTA label.
  static TextStyle get button => _m(
        size: 14.5,
        weight: FontWeight.w700,
        height: 1.15,
      );

  /// Chip / pill label.
  static TextStyle get chip => _m(
        size: 12,
        weight: FontWeight.w600,
        height: 1.15,
      );

  // -- Metrics (always tabular figures) ----------------------------------

  static TextStyle get metricHero => _m(
        size: 40,
        weight: FontWeight.w800,
        height: 1.05,
        letterSpacing: -1.0,
        color: AppColors.ink,
        tabularFigures: true,
      );

  static TextStyle get metricLarge => _m(
        size: 28,
        weight: FontWeight.w800,
        height: 1.08,
        letterSpacing: -0.6,
        color: AppColors.ink,
        tabularFigures: true,
      );

  static TextStyle get metricMedium => _m(
        size: 21,
        weight: FontWeight.w700,
        height: 1.15,
        letterSpacing: -0.35,
        color: AppColors.ink,
        tabularFigures: true,
      );

  static TextStyle get metricSmall => _m(
        size: 16,
        weight: FontWeight.w700,
        height: 1.15,
        letterSpacing: -0.2,
        color: AppColors.ink,
        tabularFigures: true,
      );
}
