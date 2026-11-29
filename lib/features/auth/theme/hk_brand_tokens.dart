import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Design tokens for the Health Keeper Midnight Navy & Electric Cyan
/// first-launch experience (Splash Screen + 3-Screen Onboarding).
class HkBrandTokens {
  HkBrandTokens._();

  // -------------------------------------------------------------------
  // Core Midnight Navy Palette
  // -------------------------------------------------------------------
  static const Color navyAbyss = Color(0xFF050B16);
  static const Color navyDeep = Color(0xFF091428);
  static const Color navyMid = Color(0xFF0E1E38);
  static const Color navySurface = Color(0xFF132746);
  static const Color navyCard = Color(0xCC112340);

  // -------------------------------------------------------------------
  // Accents: Electric Cyan, Clinical Teal & Sapphire Blue
  // -------------------------------------------------------------------
  static const Color cyanElectric = Color(0xFF22D3EE);
  static const Color cyanSoft = Color(0xFF67E8F9);
  static const Color tealAccent = Color(0xFF14B8A6);
  static const Color tealDeep = Color(0xFF0D4F63);
  static const Color blueAccent = Color(0xFF3B82F6);
  static const Color blueDeep = Color(0xFF1D4ED8);

  // Semantic accents inside product illustrations
  static const Color pulseCoral = Color(0xFFFB7185);
  static const Color emeraldShield = Color(0xFF34D399);
  static const Color violetNode = Color(0xFFA78BFA);
  static const Color amberNode = Color(0xFFFBBF24);

  // -------------------------------------------------------------------
  // Typography & Surfaces
  // -------------------------------------------------------------------
  static const Color textPrimary = Color(0xFFF4F8FC);
  static const Color textSecondary = Color(0xFFB4C6DC);
  static const Color textMuted = Color(0xFF7D95B5);
  static const Color ctaInk = Color(0xFF041322);

  static const Color glassBorder = Color(0x3D67E8F9);
  static const Color glassBorderSubtle = Color(0x2494A3B8);
  static const Color glassFill = Color(0x66122645);
  static const Color glassFillStrong = Color(0x9914294A);

  // -------------------------------------------------------------------
  // Gradients
  // -------------------------------------------------------------------
  static const LinearGradient canvasGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [navyAbyss, navyDeep, Color(0xFF0A1B33)],
    stops: [0.0, 0.55, 1.0],
  );

  static const LinearGradient ctaGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF38BDF8), cyanElectric, tealAccent],
  );

  static const LinearGradient shieldRimGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [cyanSoft, cyanElectric, blueAccent],
  );

  // -------------------------------------------------------------------
  // Radii & Spacing
  // -------------------------------------------------------------------
  static const double radiusCard = 22;
  static const double radiusTile = 16;
  static const double radiusCta = 18;
  static const double radiusPill = 999;

  // -------------------------------------------------------------------
  // Animation Timings
  // -------------------------------------------------------------------
  static const Duration splashRevealDuration = Duration(milliseconds: 1150);
  static const Duration ambientPulseDuration = Duration(milliseconds: 4200);
  static const Duration pageTransitionDuration = Duration(milliseconds: 420);
  static const Duration microInteractionDuration = Duration(milliseconds: 160);
  static const Curve smoothEase = Curves.easeOutCubic;

  // -------------------------------------------------------------------
  // Typography (Manrope — unified with AppTypography)
  // -------------------------------------------------------------------
  static TextStyle _manrope({
    required double size,
    required FontWeight weight,
    double? height,
    double letterSpacing = 0,
    Color color = textPrimary,
    bool tabular = false,
  }) {
    return GoogleFonts.manrope(
      fontSize: size,
      fontWeight: weight,
      height: height,
      letterSpacing: letterSpacing,
      color: color,
      fontFeatures: tabular ? const [FontFeature.tabularFigures()] : null,
    );
  }

  static TextStyle get brandWordmark => _manrope(
        size: 30,
        weight: FontWeight.w800,
        height: 1.15,
        letterSpacing: -0.4,
      );

  static TextStyle get tagline => _manrope(
        size: 15,
        weight: FontWeight.w500,
        height: 1.45,
        letterSpacing: 0.1,
        color: textSecondary,
      );

  static TextStyle get eyebrow => _manrope(
        size: 11,
        weight: FontWeight.w700,
        height: 1.1,
        letterSpacing: 1.4,
        color: cyanElectric,
      );

  static TextStyle get onboardingHeadline => _manrope(
        size: 27,
        weight: FontWeight.w800,
        height: 1.18,
        letterSpacing: -0.6,
      );

  static TextStyle get onboardingBody => _manrope(
        size: 15,
        weight: FontWeight.w500,
        height: 1.55,
        color: textSecondary,
      );

  static TextStyle get ctaLabel => _manrope(
        size: 15.5,
        weight: FontWeight.w800,
        height: 1.1,
        letterSpacing: 0.1,
        color: ctaInk,
      );

  static TextStyle get cardTitle => _manrope(
        size: 12.5,
        weight: FontWeight.w700,
        height: 1.2,
      );

  static TextStyle get cardMeta => _manrope(
        size: 10.5,
        weight: FontWeight.w600,
        height: 1.25,
        color: textSecondary,
      );

  static TextStyle get metricValue => _manrope(
        size: 22,
        weight: FontWeight.w800,
        height: 1.05,
        letterSpacing: -0.5,
        tabular: true,
      );
}
