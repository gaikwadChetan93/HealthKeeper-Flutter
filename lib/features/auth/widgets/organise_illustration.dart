import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/hk_brand_tokens.dart';
import 'brand_shield_emblem.dart';
import 'onboarding_controls.dart';

/// Screen 1 (Organise) illustration:
/// A 3D-inspired family healthcare ecosystem connecting floating family member
/// profiles and medical records (prescriptions, lab reports) around the
/// Health Keeper core hub with zero card collisions.
class OrganiseIllustration extends StatelessWidget {
  final double entranceProgress;
  final double ambientProgress;

  const OrganiseIllustration({
    super.key,
    required this.entranceProgress,
    required this.ambientProgress,
  });

  double _stagger(double start, double end) {
    return Curves.easeOutCubic.transform(
      ((entranceProgress - start) / (end - start)).clamp(0.0, 1.0),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hubIn = _stagger(0.0, 0.45);
    final profilesIn = _stagger(0.15, 0.65);
    final aaravIn = _stagger(0.25, 0.75);
    final rxIn = _stagger(0.35, 0.85);
    final labIn = _stagger(0.45, 0.95);
    final floatA = math.sin(ambientProgress * math.pi * 2) * 3.0;
    final floatB = math.cos(ambientProgress * math.pi * 2) * 3.0;

    return Semantics(
      label:
          'Family health profiles, prescriptions, and lab reports connected in one place',
      image: true,
      child: MediaQuery.withNoTextScaling(
        child: FittedBox(
          fit: BoxFit.contain,
          child: SizedBox(
            width: 340,
            height: 288,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // Orbital ecosystem & animated data link lines
                Positioned.fill(
                  child: CustomPaint(
                    painter: _EcosystemLinesPainter(
                      progress: entranceProgress,
                      pulse: ambientProgress,
                    ),
                  ),
                ),

                // Central Health Keeper Hub (x: 131..209, y: 96..174)
                Positioned(
                  left: 131,
                  top: 96,
                  child: Opacity(
                    opacity: 0.4 + 0.6 * hubIn,
                    child: Transform.scale(
                      scale: 0.86 + 0.14 * hubIn,
                      child: Container(
                        width: 78,
                        height: 78,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              HkBrandTokens.navySurface.withValues(alpha: 0.96),
                              HkBrandTokens.navyDeep.withValues(alpha: 0.96),
                            ],
                          ),
                          border: Border.all(
                            color: HkBrandTokens.cyanElectric
                                .withValues(alpha: 0.65),
                            width: 1.4,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: HkBrandTokens.cyanElectric
                                  .withValues(alpha: 0.25),
                              blurRadius: 24,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        alignment: Alignment.center,
                        child: BrandShieldEmblem(
                          size: 50,
                          waveformProgress: hubIn,
                          pulseIntensity: ambientProgress,
                          compact: true,
                        ),
                      ),
                    ),
                  ),
                ),

                // Top-left family profile: You
                Positioned(
                  left: 6,
                  top: 10 + floatA,
                  child: _StaggeredCard(
                    progress: profilesIn,
                    slideOffset: const Offset(-10, -8),
                    child: const _ProfileMiniCard(
                      initials: 'YO',
                      name: 'You',
                      subtitle: '14 records',
                      accent: HkBrandTokens.cyanElectric,
                    ),
                  ),
                ),

                // Top-right family profile: Maya (Mother)
                Positioned(
                  right: 6,
                  top: 14 - floatB,
                  child: _StaggeredCard(
                    progress: profilesIn,
                    slideOffset: const Offset(10, -8),
                    child: const _ProfileMiniCard(
                      initials: 'MA',
                      name: 'Maya',
                      subtitle: 'Mother · 9 files',
                      accent: HkBrandTokens.violetNode,
                    ),
                  ),
                ),

                // Mid-right family profile: Aarav (clears hub right edge x=209)
                Positioned(
                  right: 2,
                  top: 110 + floatB * 0.7,
                  child: _StaggeredCard(
                    progress: aaravIn,
                    slideOffset: const Offset(12, 0),
                    child: const _ProfileMiniCard(
                      initials: 'AA',
                      name: 'Aarav',
                      subtitle: 'Son · Vaccines',
                      accent: HkBrandTokens.tealAccent,
                    ),
                  ),
                ),

                // Mid/Bottom-left record card: Prescription
                Positioned(
                  left: 4,
                  top: 184 - floatA * 0.7,
                  child: _StaggeredCard(
                    progress: rxIn,
                    slideOffset: const Offset(-12, 10),
                    child: const _RecordMiniCard(
                      icon: Icons.receipt_long_rounded,
                      tag: 'PRESCRIPTION',
                      title: 'Vitamin D3 · 60k',
                      meta: 'Dr. Mehta · Active',
                      accent: HkBrandTokens.cyanElectric,
                    ),
                  ),
                ),

                // Bottom-right record card: Lab Report (staggered cleanly below & right)
                Positioned(
                  right: 4,
                  top: 226 + floatA * 0.6,
                  child: _StaggeredCard(
                    progress: labIn,
                    slideOffset: const Offset(10, 12),
                    child: const _RecordMiniCard(
                      icon: Icons.biotech_rounded,
                      tag: 'LAB REPORT',
                      title: 'Complete Blood Count',
                      meta: 'All markers in range',
                      accent: HkBrandTokens.emeraldShield,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StaggeredCard extends StatelessWidget {
  final double progress;
  final Offset slideOffset;
  final Widget child;

  const _StaggeredCard({
    required this.progress,
    required this.slideOffset,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final inv = 1.0 - progress;
    return Opacity(
      opacity: progress,
      child: Transform.translate(
        offset: Offset(slideOffset.dx * inv, slideOffset.dy * inv),
        child: Transform.scale(
          scale: 0.92 + 0.08 * progress,
          child: child,
        ),
      ),
    );
  }
}

class _ProfileMiniCard extends StatelessWidget {
  final String initials;
  final String name;
  final String subtitle;
  final Color accent;

  const _ProfileMiniCard({
    required this.initials,
    required this.name,
    required this.subtitle,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return OnboardingGlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
      borderColor: accent.withValues(alpha: 0.38),
      radius: 14,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: accent.withValues(alpha: 0.18),
              border: Border.all(
                color: accent.withValues(alpha: 0.72),
                width: 1.2,
              ),
            ),
            alignment: Alignment.center,
            child: Text(
              initials,
              style: HkBrandTokens.cardMeta.copyWith(
                fontSize: 9.5,
                color: HkBrandTokens.textPrimary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 7),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(name, style: HkBrandTokens.cardTitle.copyWith(fontSize: 12)),
              Text(subtitle,
                  style: HkBrandTokens.cardMeta.copyWith(fontSize: 9.5)),
            ],
          ),
        ],
      ),
    );
  }
}

class _RecordMiniCard extends StatelessWidget {
  final IconData icon;
  final String tag;
  final String title;
  final String meta;
  final Color accent;

  const _RecordMiniCard({
    required this.icon,
    required this.tag,
    required this.title,
    required this.meta,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return OnboardingGlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      borderColor: accent.withValues(alpha: 0.34),
      radius: 15,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(9),
              color: accent.withValues(alpha: 0.16),
            ),
            child: Icon(icon, size: 15, color: accent),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                tag,
                style: HkBrandTokens.eyebrow.copyWith(
                  fontSize: 8.0,
                  letterSpacing: 0.9,
                  color: accent,
                ),
              ),
              const SizedBox(height: 1),
              Text(title,
                  style: HkBrandTokens.cardTitle.copyWith(fontSize: 11.5)),
              Text(meta, style: HkBrandTokens.cardMeta.copyWith(fontSize: 9.5)),
            ],
          ),
        ],
      ),
    );
  }
}

class _EcosystemLinesPainter extends CustomPainter {
  final double progress;
  final double pulse;

  _EcosystemLinesPainter({required this.progress, required this.pulse});

  @override
  void paint(Canvas canvas, Size size) {
    const hub = Offset(170, 135);
    const targets = [
      Offset(66, 38),
      Offset(270, 40),
      Offset(282, 134),
      Offset(74, 210),
      Offset(252, 252),
    ];

    final orbitPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..color = HkBrandTokens.cyanSoft.withValues(alpha: 0.11 * progress);
    canvas.drawCircle(hub, 68, orbitPaint);
    canvas.drawCircle(hub, 118, orbitPaint);

    final linePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;

    final nodePaint = Paint()..style = PaintingStyle.fill;

    for (var i = 0; i < targets.length; i++) {
      final t = targets[i];
      final lineEnd = Offset.lerp(hub, t, progress)!;
      linePaint.shader = LinearGradient(
        colors: [
          HkBrandTokens.cyanElectric.withValues(alpha: 0.55 * progress),
          HkBrandTokens.tealAccent.withValues(alpha: 0.12 * progress),
        ],
      ).createShader(Rect.fromPoints(hub, t));
      canvas.drawLine(hub, lineEnd, linePaint);

      if (progress > 0.6) {
        final travel = ((pulse + i * 0.21) % 1.0);
        final dotPos = Offset.lerp(hub, t, travel)!;
        nodePaint.color = HkBrandTokens.cyanSoft.withValues(alpha: 0.8);
        canvas.drawCircle(dotPos, 2.2, nodePaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _EcosystemLinesPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.pulse != pulse;
  }
}
