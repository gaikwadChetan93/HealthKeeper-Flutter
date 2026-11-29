import 'package:flutter/material.dart';

/// Shared soft-shadow recipes using subtle clinical-navy ambient shadows.
class AppShadows {
  AppShadows._();

  /// Barely-there elevation for list tiles and form containers.
  static const List<BoxShadow> subtle = [
    BoxShadow(color: Color(0x080A2540), offset: Offset(0, 1), blurRadius: 3),
  ];

  /// Standard raised card — subtle hairline edge + soft navy ambient glow.
  static const List<BoxShadow> card = [
    BoxShadow(color: Color(0x080A2540), offset: Offset(0, 1), blurRadius: 3),
    BoxShadow(
      color: Color(0x140A2540),
      offset: Offset(0, 10),
      blurRadius: 24,
      spreadRadius: -12,
    ),
  ];

  /// Larger raised card (hero cards, charts, summary banners).
  static const List<BoxShadow> cardLarge = [
    BoxShadow(color: Color(0x0A0A2540), offset: Offset(0, 2), blurRadius: 4),
    BoxShadow(
      color: Color(0x1A0A2540),
      offset: Offset(0, 14),
      blurRadius: 28,
      spreadRadius: -14,
    ),
  ];

  /// Teal glow under primary CTA buttons and active FABs.
  static const List<BoxShadow> primaryGlow = [
    BoxShadow(
      color: Color(0x3D0F766E),
      offset: Offset(0, 8),
      blurRadius: 18,
      spreadRadius: -4,
    ),
  ];

  /// Floating navigation bar / sheet / toast shadow.
  static const List<BoxShadow> floating = [
    BoxShadow(
      color: Color(0x1F091428),
      offset: Offset(0, 10),
      blurRadius: 28,
      spreadRadius: -8,
    ),
  ];
}
