import 'package:flutter/material.dart';

/// Health Keeper redesign palette — forest green (#1E4D3B) on bone (#F2EEE6).
///
/// Tokens are named by role (background / surface / border / ink / muted)
/// rather than by raw hue, so screens read `AppColors.ink` instead of a hex
/// literal. Source of truth: the Claude Design export's `Health Keeper.dc.html`.
class AppColors {
  AppColors._();

  /// Role colours (background, surface, ink, muted text, borders, status) have a
  /// light and a dark value; the app sets which one is current from the active
  /// theme (see [setBrightness], called in `app.dart`), and rebuilds the screens
  /// when it changes. Brand hues stay the same in both.
  static bool _dark = false;

  static bool get isDark => _dark;

  static void setBrightness(Brightness b) => _dark = b == Brightness.dark;

  /// Runs [build] with the palette for [b] (used to build each ThemeData with its
  /// own colours), then puts the current palette back.
  static T using<T>(Brightness b, T Function() build) {
    final was = _dark;
    _dark = b == Brightness.dark;
    try {
      return build();
    } finally {
      _dark = was;
    }
  }

  // ---------------------------------------------------------------------
  // Brand
  // ---------------------------------------------------------------------

  /// Primary brand green. Buttons, active tab, links, focus rings.
  static Color get primary =>
      _dark ? const Color(0xFF9BC7AC) : const Color(0xFF1E4D3B);

  /// Pressed / hovered state of [primary].
  static Color get primaryDark =>
      _dark ? const Color(0xFF7FB394) : const Color(0xFF143329);

  /// Tinted green surface used behind chips, badges and the "Active" pill.
  static Color get primaryContainer =>
      _dark ? const Color(0xFF24392E) : const Color(0xFFE7EEE9);

  /// Slightly deeper tinted green surface used for privacy/trust callouts.
  static Color get primarySoft =>
      _dark ? const Color(0xFF1F3329) : const Color(0xFFEAF0EB);

  /// Border colour paired with [primarySoft] callouts.
  static Color get primarySoftBorder =>
      _dark ? const Color(0xFF2D4637) : const Color(0xFFD8E3DB);

  /// Off-white text/icons drawn on top of [primary] or [inkStrong].
  static Color get onPrimary =>
      _dark ? const Color(0xFF0D1F16) : const Color(0xFFF7F4EE);

  // Backward-compatible aliases used before the redesign.
  static Color get primaryLight => primaryContainer;

  // ---------------------------------------------------------------------
  // Background / surface / border
  // ---------------------------------------------------------------------

  /// App canvas colour ("bone"). Scaffold background.
  static Color get background =>
      _dark ? const Color(0xFF101714) : const Color(0xFFF2EEE6);

  /// Card / sheet / list-tile fill.
  static Color get surface =>
      _dark ? const Color(0xFF19211D) : const Color(0xFFFFFFFF);

  /// Neutral warm surface used for stat tiles, tag chips, subtle callouts.
  static Color get surfaceMuted =>
      _dark ? const Color(0xFF222B26) : const Color(0xFFEFEBE1);

  /// Hairline border around cards and tiles.
  static Color get border =>
      _dark ? const Color(0xFF2F3833) : const Color(0xFFE3DED3);

  /// Lighter divider between rows inside a card.
  static Color get divider =>
      _dark ? const Color(0xFF27302B) : const Color(0xFFEDE9DF);

  /// Even lighter divider used inside dense field lists.
  static Color get dividerFaint =>
      _dark ? const Color(0xFF222A26) : const Color(0xFFF3F0E8);

  /// Dashed-border colour for "add" affordances.
  static Color get borderDashed =>
      _dark ? const Color(0xFF46514B) : const Color(0xFFCFC8BA);

  // ---------------------------------------------------------------------
  // Text
  // ---------------------------------------------------------------------

  /// Primary reading text ("ink").
  static Color get ink =>
      _dark ? const Color(0xFFEDEAE1) : const Color(0xFF17211C);

  /// Deepest ink — used for dark surfaces (splash, doc viewer, scanner bg).
  static const inkStrong = Color(0xFF143329);

  /// Secondary text — captions, meta rows, muted labels.
  static Color get textMuted =>
      _dark ? const Color(0xFFA3ADA7) : const Color(0xFF8A9490);

  /// Tertiary text — dates, eyebrow labels, timestamps.
  static Color get textMuted2 =>
      _dark ? const Color(0xFF8B958F) : const Color(0xFFA6ACA5);

  /// Body copy in secondary paragraphs (onboarding, empty states).
  static Color get textMuted3 =>
      _dark ? const Color(0xFFB3BCB6) : const Color(0xFF6E7873);

  /// Slightly darker muted body text.
  static Color get textMuted4 =>
      _dark ? const Color(0xFFC4CCC6) : const Color(0xFF5A655F);

  /// Default icon / label colour on nav and secondary actions.
  static Color get textMuted5 =>
      _dark ? const Color(0xFFB8C1BB) : const Color(0xFF4C5852);

  /// Faint text — chevrons, disabled affordances.
  static Color get textFaint =>
      _dark ? const Color(0xFF5C6660) : const Color(0xFFC2C8C2);

  /// Faintest text — chart axis labels.
  static Color get textFaint2 =>
      _dark ? const Color(0xFF6B756F) : const Color(0xFFB4BAB4);

  // ---------------------------------------------------------------------
  // Status
  // ---------------------------------------------------------------------

  static Color get success =>
      _dark ? const Color(0xFF8FC9A6) : const Color(0xFF2F6B4F);
  static Color get successBg =>
      _dark ? const Color(0xFF1E3127) : const Color(0xFFE7EEE9);

  static Color get warning =>
      _dark ? const Color(0xFFE0B477) : const Color(0xFF8C5F22);
  static Color get warningBg =>
      _dark ? const Color(0xFF3A2E1C) : const Color(0xFFF8EFE3);
  static Color get warningSurface =>
      _dark ? const Color(0xFF2C251A) : const Color(0xFFFBF6EE);
  static Color get warningBorder =>
      _dark ? const Color(0xFF4D3E27) : const Color(0xFFEADCC6);

  static Color get error =>
      _dark ? const Color(0xFFE5A498) : const Color(0xFFA2402F);
  static Color get errorBg =>
      _dark ? const Color(0xFF3A211C) : const Color(0xFFFCF6F4);
  static Color get errorBorder =>
      _dark ? const Color(0xFF55322A) : const Color(0xFFE7D3CE);

  // ---------------------------------------------------------------------
  // Dark surfaces (splash / scanner / document viewer)
  // ---------------------------------------------------------------------

  static const splashBackground = Color(0xFF143329);
  static const scannerBackground = Color(0xFF0D1310);
  static const scannerGlow = Color(0xFF25302A);
  static const scanGuide = Color(0xFF9BC7AC);

  // ---------------------------------------------------------------------
  // Accent hues — shared across vital tiles and record categories
  // ---------------------------------------------------------------------

  static const hueBloodPressure = Color(0xFFB4553F);
  static const hueHeartRate = Color(0xFFA8455C);
  static const hueGlucose = Color(0xFF7A5AA0);
  static const hueOxygen = Color(0xFF3D6E8F);
  static const hueWeight = Color(0xFF2F6B4F);
  static const hueTemperature = Color(0xFFB07C3A);
  static const hueSleep = Color(0xFF4F5B9E);
  static const hueHydration = Color(0xFF3D8B8B);
  static const hueActivity = Color(0xFF5E7C3A);
  static const hueDocument = Color(0xFF6E7873);

  /// Blends [hue] over white the way the design's `color-mix(in oklab, hue
  /// X%, #fff)` produces soft icon-chip backgrounds. `amount` is the
  /// proportion of [hue] mixed in (design typically uses 0.10–0.16).
  static Color tint(Color hue, [double amount = 0.13]) {
    return Color.alphaBlend(hue.withValues(alpha: amount), surface);
  }

  // ---------------------------------------------------------------------
  // Legacy / still-referenced tokens (retuned to the new palette)
  // ---------------------------------------------------------------------

  static Color get mediumGray => textMuted;
  static Color get darkGray => ink;

  static const darkSurface = Color(0xFF12181C);
  static const darkSurfaceVariant = Color(0xFF1B2420);
  static const darkOnSurfaceVariant = Color(0xFFAEB8B2);

  static const avatarColors = [
    hueWeight,
    hueGlucose,
    hueTemperature,
    hueOxygen,
    hueSleep,
    hueHeartRate,
  ];

  static Color get zoneCriticalLow => error;
  static Color get zoneWarning => warning;
  static Color get zoneNormal => success;
  static Color get zoneCriticalHigh => error;

  static const paywallPurple = Color(0xFF7A5AA0);
  static const paywallPink = Color(0xFFA8455C);
  static const paywallYellow = Color(0xFFB07C3A);

  static Color get syncPending => warning;
  static Color get syncFailed => error;
  static Color get syncSuccess => success;

  /// Get avatar color by index (cycles through palette).
  static Color getAvatarColor(int index) =>
      avatarColors[index % avatarColors.length];

  // ---------------------------------------------------------------------
  // Material ColorScheme
  // ---------------------------------------------------------------------

  static const lightColorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF1E4D3B),
    onPrimary: Color(0xFFF7F4EE),
    primaryContainer: Color(0xFFE7EEE9),
    onPrimaryContainer: Color(0xFF1E4D3B),
    secondary: hueOxygen,
    onSecondary: Colors.white,
    secondaryContainer: Color(0xFFDCE7EC),
    onSecondaryContainer: Color(0xFF17323F),
    surface: Color(0xFFFFFFFF),
    onSurface: Color(0xFF17211C),
    surfaceContainerHighest: Color(0xFFF2EEE6),
    onSurfaceVariant: Color(0xFF8A9490),
    error: Color(0xFFA2402F),
    onError: Colors.white,
    outline: Color(0xFFE3DED3),
    outlineVariant: Color(0xFFEDE9DF),
    inverseSurface: inkStrong,
    onInverseSurface: Color(0xFFF7F4EE),
  );

  static const darkColorScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFF9BC7AC),
    onPrimary: Color(0xFF0D1F16),
    primaryContainer: Color(0xFF24392E),
    onPrimaryContainer: Color(0xFFCFE8D8),
    secondary: Color(0xFF8FB6C9),
    onSecondary: Color(0xFF0D1F16),
    secondaryContainer: Color(0xFF223842),
    onSecondaryContainer: Color(0xFFD6E7EC),
    surface: Color(0xFF19211D),
    onSurface: Color(0xFFEDEAE1),
    surfaceContainerHighest: Color(0xFF101714),
    onSurfaceVariant: darkOnSurfaceVariant,
    error: Color(0xFFE5A498),
    onError: Color(0xFF3A0A03),
    outline: Color(0xFF2F3833),
    outlineVariant: Color(0xFF2A322D),
    inverseSurface: Color(0xFFEDEAE1),
    onInverseSurface: Color(0xFF19211D),
  );
}
