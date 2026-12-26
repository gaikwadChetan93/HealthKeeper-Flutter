import 'package:flutter/material.dart';

import '../../features/auth/theme/hk_brand_tokens.dart';

/// Health Keeper unified light-first design palette.
///
/// Extends [HkBrandTokens] (Midnight Navy, Clinical Teal, Sapphire Blue, and
/// Electric Cyan from the Splash & Onboarding brand identity) into a calm,
/// clinical-minimalist light experience built on pure white cards and cool
/// mist neutral surfaces.
class AppColors {
  AppColors._();

  // ---------------------------------------------------------------------
  // Brand & Core Accents (derived from HkBrandTokens)
  // ---------------------------------------------------------------------

  /// Primary brand ink & high-trust clinical navy (matches HkBrandTokens.navyDeep).
  static const navy = HkBrandTokens.navyDeep;
  static const navyAbyss = HkBrandTokens.navyAbyss;
  static const navyMid = HkBrandTokens.navyMid;

  /// Primary interactive brand accent — Clinical Teal (WCAG AA on white).
  static const primary = Color(0xFF0F766E);

  /// Pressed / hovered state of [primary].
  static const primaryDark = Color(0xFF115E59);

  /// Bright teal highlight (matches HkBrandTokens.tealAccent).
  static const tealBright = HkBrandTokens.tealAccent;

  /// Sapphire blue secondary highlight (matches HkBrandTokens.blueAccent).
  static const blueAccent = Color(0xFF2563EB);
  static const blueSoft = Color(0xFFEFF6FF);

  /// Electric cyan micro-highlight (matches HkBrandTokens.cyanElectric).
  static const cyanAccent = Color(0xFF0891B2);
  static const cyanGlow = HkBrandTokens.cyanElectric;

  /// Soft teal-tinted surface behind active pills, badges, and trust callouts.
  static const primaryContainer = Color(0xFFE6F4F1);
  static const primarySoft = Color(0xFFF0FAF8);
  static const primarySoftBorder = Color(0xFFC7E7E1);

  /// Crisp white/off-white text & icons on top of [primary] or [navy].
  static const onPrimary = Color(0xFFFFFFFF);
  static const primaryLight = primaryContainer;

  // ---------------------------------------------------------------------
  // Light-First Canvas, Surfaces & Hairlines
  // ---------------------------------------------------------------------

  /// Soft neutral cool-mist canvas for all authenticated screens.
  static const background = Color(0xFFF4F7FA);

  /// Pure white elevated card / sheet / tile surface.
  static const surface = Color(0xFFFFFFFF);

  /// Subtle cool slate surface for stat tiles, tag chips, and recessed groups.
  static const surfaceMuted = Color(0xFFECF1F6);

  /// Crisp hairline border around cards, inputs, and tiles.
  static const border = Color(0xFFDCE4EE);

  /// Soft divider between rows inside a card.
  static const divider = Color(0xFFE8EEF5);

  /// Faint divider inside dense form field groups.
  static const dividerFaint = Color(0xFFF1F5F9);

  /// Dashed border for "add" affordances.
  static const borderDashed = Color(0xFFCBD5E1);

  // ---------------------------------------------------------------------
  // Typography Ink Hierarchy (high readability for older adults)
  // ---------------------------------------------------------------------

  /// Primary reading ink — deep clinical navy-slate.
  static const ink = Color(0xFF0F172A);

  /// Deepest brand navy for dark headers, tooltips, and splash handoff.
  static const inkStrong = HkBrandTokens.navyDeep;

  /// Secondary text — captions, metadata, muted labels (WCAG AA on white).
  static const textMuted = Color(0xFF64748B);

  /// Tertiary text — eyebrow labels, timestamps.
  static const textMuted2 = Color(0xFF64748B);

  /// Body copy in secondary paragraphs (onboarding, empty states).
  static const textMuted3 = Color(0xFF475569);

  /// Primary prose body copy.
  static const textMuted4 = Color(0xFF334155);

  /// Default icon / label colour on nav, field labels, and secondary actions.
  static const textMuted5 = Color(0xFF334155);

  /// Subtle chevrons & disabled affordances.
  static const textFaint = Color(0xFF94A3B8);

  /// Faintest text — chart axis labels.
  static const textFaint2 = Color(0xFF64748B);

  // ---------------------------------------------------------------------
  // Semantic Status Colors (accessible contrast + paired with icons/labels)
  // ---------------------------------------------------------------------

  static const success = Color(0xFF0F766E);
  static const successBg = Color(0xFFECFDF5);
  static const successBorder = Color(0xFFA7F3D0);

  static const warning = Color(0xFFB45309);
  static const warningBg = Color(0xFFFFFBEB);
  static const warningSurface = Color(0xFFFFFBEB);
  static const warningBorder = Color(0xFFFDE68A);

  static const error = Color(0xFFB91C1C);
  static const errorBg = Color(0xFFFEF2F2);
  static const errorBorder = Color(0xFFFECACA);

  // ---------------------------------------------------------------------
  // Brand Gradients (restrained light-first + selective dark splash)
  // ---------------------------------------------------------------------

  static const LinearGradient brandHeaderGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF091428), Color(0xFF0F2942), Color(0xFF0D4F63)],
  );

  static const LinearGradient primaryCtaGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0F766E), Color(0xFF0D9488)],
  );

  static const LinearGradient subtleSurfaceGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFFFFF), Color(0xFFF0F9FF)],
  );

  // ---------------------------------------------------------------------
  // Dark surfaces (Splash & Onboarding brand intro only)
  // ---------------------------------------------------------------------

  static const splashBackground = HkBrandTokens.navyAbyss;
  static const scannerBackground = HkBrandTokens.navyAbyss;
  static const scannerGlow = HkBrandTokens.navySurface;
  static const scanGuide = HkBrandTokens.cyanSoft;

  // ---------------------------------------------------------------------
  // Accent Hues — harmonized across vital tiles, record categories, avatars
  // ---------------------------------------------------------------------

  static const hueBloodPressure = Color(0xFFDC2626);
  static const hueHeartRate = Color(0xFFE11D48);
  static const hueGlucose = Color(0xFF7C3AED);
  static const hueOxygen = Color(0xFF0284C7);
  static const hueWeight = Color(0xFF0F766E);
  static const hueTemperature = Color(0xFFD97706);
  static const hueSleep = Color(0xFF4F46E5);
  static const hueHydration = Color(0xFF0891B2);
  static const hueActivity = Color(0xFF059669);
  static const hueDocument = Color(0xFF334155);

  /// Softly blends [hue] over white for icon-chip backgrounds.
  static Color tint(Color hue, [double amount = 0.12]) {
    return Color.alphaBlend(hue.withValues(alpha: amount), surface);
  }

  // ---------------------------------------------------------------------
  // Legacy / Semantic Aliases
  // ---------------------------------------------------------------------

  static const mediumGray = textMuted;
  static const darkGray = ink;

  static const darkSurface = HkBrandTokens.navyDeep;
  static const darkSurfaceVariant = HkBrandTokens.navyMid;
  static const darkOnSurfaceVariant = HkBrandTokens.textSecondary;

  static const avatarColors = [
    Color(0xFF0F766E), // Clinical Teal
    Color(0xFF2563EB), // Sapphire Blue
    Color(0xFF7C3AED), // Iris Violet
    Color(0xFF0891B2), // Ocean Cyan
    Color(0xFFD97706), // Warm Amber
    Color(0xFFE11D48), // Rose Pulse
  ];

  static const zoneCriticalLow = error;
  static const zoneWarning = warning;
  static const zoneNormal = success;
  static const zoneCriticalHigh = error;

  // ── Body Insights ──
  // The same colours as the 3D viewer (tool/anatomy/viewer/logic.mjs). No red: results
  // are only compared with a range, and there is no validated severity scale.
  static const bodyInfo = Color(0xFF4F8FD9);
  static const bodyAttention = Color(0xFFF2A33A);
  static const bodyHistory = Color(0xFF7D8CA6);
  static const bodyNeutral = Color(0xFFCBD5E1);

  /// Text on light surfaces for outside-range results (amber with enough contrast).
  static const bodyAttentionText = warning;

  static const paywallPurple = blueAccent;
  static const paywallPink = tealBright;
  static const paywallYellow = warning;

  static const syncPending = warning;
  static const syncFailed = error;
  static const syncSuccess = success;

  static Color getAvatarColor(int index) =>
      avatarColors[index % avatarColors.length];

  // ---------------------------------------------------------------------
  // Material 3 ColorSchemes
  // ---------------------------------------------------------------------

  static const lightColorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: primary,
    onPrimary: onPrimary,
    primaryContainer: primaryContainer,
    onPrimaryContainer: primaryDark,
    secondary: blueAccent,
    onSecondary: Colors.white,
    secondaryContainer: blueSoft,
    onSecondaryContainer: navy,
    surface: surface,
    onSurface: ink,
    surfaceContainerHighest: surfaceMuted,
    onSurfaceVariant: textMuted,
    error: error,
    onError: Colors.white,
    errorContainer: errorBg,
    onErrorContainer: error,
    outline: border,
    outlineVariant: divider,
    inverseSurface: inkStrong,
    onInverseSurface: Color(0xFFF4F8FC),
  );

  static const darkColorScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: HkBrandTokens.cyanElectric,
    onPrimary: HkBrandTokens.ctaInk,
    primaryContainer: HkBrandTokens.navySurface,
    onPrimaryContainer: HkBrandTokens.cyanSoft,
    secondary: HkBrandTokens.tealAccent,
    onSecondary: HkBrandTokens.ctaInk,
    secondaryContainer: HkBrandTokens.navyMid,
    onSecondaryContainer: HkBrandTokens.textPrimary,
    surface: HkBrandTokens.navyDeep,
    onSurface: HkBrandTokens.textPrimary,
    surfaceContainerHighest: HkBrandTokens.navyMid,
    onSurfaceVariant: HkBrandTokens.textSecondary,
    error: HkBrandTokens.pulseCoral,
    onError: HkBrandTokens.ctaInk,
    outline: Color(0xFF1E3A5F),
    outlineVariant: Color(0xFF152A47),
    inverseSurface: HkBrandTokens.textPrimary,
    onInverseSurface: HkBrandTokens.navyAbyss,
  );
}
