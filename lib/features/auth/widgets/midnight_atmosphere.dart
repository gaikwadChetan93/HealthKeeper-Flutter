import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/hk_brand_tokens.dart';

/// Atmospheric Midnight Navy canvas with subtle ambient radial lighting,
/// faint precision orbital arcs, and controlled low-alpha micro-particles.
///
/// Respects system reduced-motion settings automatically.
class MidnightAtmosphere extends StatefulWidget {
  final Widget child;
  final Color primaryGlow;
  final Color secondaryGlow;
  final Alignment glowAlignment;
  final double glowScale;

  const MidnightAtmosphere({
    super.key,
    required this.child,
    this.primaryGlow = HkBrandTokens.cyanElectric,
    this.secondaryGlow = HkBrandTokens.tealDeep,
    this.glowAlignment = const Alignment(0, -0.32),
    this.glowScale = 1.0,
  });

  @override
  State<MidnightAtmosphere> createState() => _MidnightAtmosphereState();
}

class _MidnightAtmosphereState extends State<MidnightAtmosphere>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ambientController;
  bool _animationsDisabled = false;

  @override
  void initState() {
    super.initState();
    _ambientController = AnimationController(
      vsync: this,
      duration: HkBrandTokens.ambientPulseDuration,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disabled = MediaQuery.disableAnimationsOf(context);
    if (disabled != _animationsDisabled ||
        (!_ambientController.isAnimating && !disabled)) {
      _animationsDisabled = disabled;
      if (disabled) {
        _ambientController.stop();
        _ambientController.value = 0.25;
      } else if (!_ambientController.isAnimating) {
        _ambientController.repeat(reverse: true);
      }
    }
  }

  @override
  void dispose() {
    _ambientController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: HkBrandTokens.canvasGradient,
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(
            child: AnimatedBuilder(
              animation: _ambientController,
              builder: (_, __) => CustomPaint(
                painter: _AtmospherePainter(
                  t: _ambientController.value,
                  primaryGlow: widget.primaryGlow,
                  secondaryGlow: widget.secondaryGlow,
                  glowAlignment: widget.glowAlignment,
                  glowScale: widget.glowScale,
                ),
                isComplex: true,
              ),
            ),
          ),
          widget.child,
        ],
      ),
    );
  }
}

class _AtmospherePainter extends CustomPainter {
  final double t;
  final Color primaryGlow;
  final Color secondaryGlow;
  final Alignment glowAlignment;
  final double glowScale;

  static final List<_ParticleSeed> _particles = List.generate(14, (i) {
    final angle = i * 2.39996; // Golden angle spread
    final radius = 0.18 + (i % 5) * 0.14;
    return _ParticleSeed(
      xFrac: (0.5 + math.cos(angle) * radius * 0.85).clamp(0.08, 0.92),
      yFrac: (0.42 + math.sin(angle) * radius * 0.72).clamp(0.08, 0.88),
      size: 1.2 + (i % 3) * 0.75,
      phase: i * 0.45,
      alpha: 0.14 + (i % 4) * 0.06,
    );
  });

  _AtmospherePainter({
    required this.t,
    required this.primaryGlow,
    required this.secondaryGlow,
    required this.glowAlignment,
    required this.glowScale,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(
      size.width * (0.5 + glowAlignment.x * 0.5),
      size.height * (0.5 + glowAlignment.y * 0.5),
    );
    final baseRadius = size.shortestSide * 0.72 * glowScale;
    final breathe = 1.0 + math.sin(t * math.pi) * 0.06;

    // Soft atmospheric secondary teal/blue wash
    final secondaryPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          secondaryGlow.withValues(alpha: 0.38),
          secondaryGlow.withValues(alpha: 0.12),
          Colors.transparent,
        ],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(
        Rect.fromCircle(center: center, radius: baseRadius * 1.35 * breathe),
      );
    canvas.drawCircle(center, baseRadius * 1.35 * breathe, secondaryPaint);

    // Focused electric cyan core halo
    final primaryPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          primaryGlow.withValues(alpha: 0.18),
          primaryGlow.withValues(alpha: 0.05),
          Colors.transparent,
        ],
        stops: const [0.0, 0.48, 1.0],
      ).createShader(
        Rect.fromCircle(center: center, radius: baseRadius * 0.88 * breathe),
      );
    canvas.drawCircle(center, baseRadius * 0.88 * breathe, primaryPaint);

    // Subtle precision orbital rings centered behind hero area
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.85;

    for (var i = 1; i <= 3; i++) {
      final r = size.shortestSide * (0.24 + i * 0.13);
      ringPaint.color = HkBrandTokens.cyanSoft
          .withValues(alpha: (0.09 - i * 0.022).clamp(0.02, 0.1));
      canvas.drawCircle(center, r, ringPaint);
    }

    // Controlled ambient micro-particles
    final particlePaint = Paint()..style = PaintingStyle.fill;
    for (final p in _particles) {
      final driftY = math.sin(t * math.pi * 2 + p.phase) * 7.0;
      final driftX = math.cos(t * math.pi + p.phase) * 4.0;
      final pulseAlpha =
          p.alpha * (0.65 + 0.35 * math.sin(t * math.pi * 2 + p.phase));
      particlePaint.color =
          HkBrandTokens.cyanSoft.withValues(alpha: pulseAlpha);
      canvas.drawCircle(
        Offset(p.xFrac * size.width + driftX, p.yFrac * size.height + driftY),
        p.size,
        particlePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _AtmospherePainter oldDelegate) {
    return oldDelegate.t != t ||
        oldDelegate.primaryGlow != primaryGlow ||
        oldDelegate.secondaryGlow != secondaryGlow ||
        oldDelegate.glowAlignment != glowAlignment ||
        oldDelegate.glowScale != glowScale;
  }
}

class _ParticleSeed {
  final double xFrac;
  final double yFrac;
  final double size;
  final double phase;
  final double alpha;

  const _ParticleSeed({
    required this.xFrac,
    required this.yFrac,
    required this.size,
    required this.phase,
    required this.alpha,
  });
}
