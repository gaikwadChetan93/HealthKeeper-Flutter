import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/hk_brand_tokens.dart';

/// Signature Health Keeper emblem: a beveled 3D-inspired luminous shield
/// housing an integrated medical cross and a sweeping ECG heartbeat waveform.
///
/// Rendered at full hero scale on [SplashScreen] and compact scale in the
/// onboarding header for unmistakable brand continuity.
class BrandShieldEmblem extends StatelessWidget {
  final double size;

  /// Progress of the ECG waveform draw-in (0.0 to 1.0).
  final double waveformProgress;

  /// Ambient glow intensity multiplier (0.0 to 1.0).
  final double pulseIntensity;

  /// Compact mode omits outer aura & cross detail for crisp small-size rendering.
  final bool compact;

  const BrandShieldEmblem({
    super.key,
    this.size = 136,
    this.waveformProgress = 1.0,
    this.pulseIntensity = 0.65,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Health Keeper shield emblem',
      image: true,
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _ShieldEmblemPainter(
            waveformProgress: waveformProgress.clamp(0.0, 1.0),
            pulseIntensity: pulseIntensity.clamp(0.0, 1.0),
            compact: compact,
          ),
        ),
      ),
    );
  }
}

class _ShieldEmblemPainter extends CustomPainter {
  final double waveformProgress;
  final double pulseIntensity;
  final bool compact;

  _ShieldEmblemPainter({
    required this.waveformProgress,
    required this.pulseIntensity,
    required this.compact,
  });

  Path _buildShieldPath(Size size, double inset) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final top = h * 0.08 + inset;
    final shoulderY = h * 0.21 + inset * 0.5;
    final sideX = w * 0.13 + inset;
    final rightX = w - sideX;
    final waistY = h * 0.53;
    final bottom = h * 0.93 - inset;

    return Path()
      ..moveTo(cx, top)
      // Top-right bevelled arch
      ..cubicTo(
        cx + w * 0.16,
        top + h * 0.02,
        rightX - w * 0.04,
        shoulderY - h * 0.03,
        rightX,
        shoulderY,
      )
      // Right outer flank tapering into shield tip
      ..cubicTo(
        rightX,
        waistY,
        cx + w * 0.22,
        h * 0.77,
        cx,
        bottom,
      )
      // Left outer flank from tip up to left shoulder
      ..cubicTo(
        cx - w * 0.22,
        h * 0.77,
        sideX,
        waistY,
        sideX,
        shoulderY,
      )
      // Top-left bevelled arch back to apex
      ..cubicTo(
        sideX + w * 0.04,
        shoulderY - h * 0.03,
        cx - w * 0.16,
        top + h * 0.02,
        cx,
        top,
      )
      ..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.5);

    // 1. Backlit atmospheric halo behind the 3D shield
    if (!compact) {
      final auraPaint = Paint()
        ..shader = RadialGradient(
          colors: [
            HkBrandTokens.cyanElectric
                .withValues(alpha: 0.28 * (0.7 + 0.3 * pulseIntensity)),
            HkBrandTokens.tealAccent.withValues(alpha: 0.10),
            Colors.transparent,
          ],
          stops: const [0.0, 0.55, 1.0],
        ).createShader(
          Rect.fromCircle(center: center, radius: size.width * 0.62),
        );
      canvas.drawCircle(center, size.width * 0.62, auraPaint);
    }

    final outerShield = _buildShieldPath(size, 0);

    // 2. Drop shadow for physical 3D elevation
    if (!compact) {
      canvas.drawShadow(
        outerShield.shift(Offset(0, size.height * 0.035)),
        HkBrandTokens.navyAbyss,
        size.width * 0.12,
        true,
      );
    }

    // 3. Outer 3D beveled shell gradient
    final bodyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF1A3A68),
          Color(0xFF0E2344),
          Color(0xFF08162E),
        ],
        stops: [0.0, 0.52, 1.0],
      ).createShader(Offset.zero & size);
    canvas.drawPath(outerShield, bodyPaint);

    // 4. Inner recessed glass face
    final innerShield = _buildShieldPath(size, size.width * 0.065);
    final innerPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF173862),
          Color(0xFF0B1C38),
        ],
      ).createShader(Offset.zero & size);
    canvas.drawPath(innerShield, innerPaint);

    // 5. Specular top-left glass reflection clipped inside inner shield
    canvas.save();
    canvas.clipPath(innerShield);
    final highlightPath = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width * 0.72, 0)
      ..lineTo(size.width * 0.24, size.height * 0.58)
      ..lineTo(0, size.height * 0.45)
      ..close();
    final highlightPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withValues(alpha: compact ? 0.14 : 0.11),
          Colors.white.withValues(alpha: 0.0),
        ],
      ).createShader(Offset.zero & size);
    canvas.drawPath(highlightPath, highlightPaint);

    // Subtle integrated medical cross behind the waveform
    if (!compact) {
      final crossColor = HkBrandTokens.cyanSoft.withValues(alpha: 0.12);
      final crossPaint = Paint()..color = crossColor;
      final armW = size.width * 0.10;
      final armL = size.width * 0.34;
      final crossCenter = Offset(size.width * 0.5, size.height * 0.49);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: crossCenter, width: armW, height: armL),
          Radius.circular(armW * 0.35),
        ),
        crossPaint,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: crossCenter, width: armL, height: armW),
          Radius.circular(armW * 0.35),
        ),
        crossPaint,
      );
    }
    canvas.restore();

    // 6. Luminous cyan rim stroke around outer & inner shield
    final outerRimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = compact ? 1.6 : 2.2
      ..shader =
          HkBrandTokens.shieldRimGradient.createShader(Offset.zero & size);
    canvas.drawPath(outerShield, outerRimPaint);

    if (!compact) {
      final innerRimPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9
        ..color = HkBrandTokens.cyanSoft.withValues(alpha: 0.26);
      canvas.drawPath(innerShield, innerRimPaint);
    }

    // 7. Animated ECG Heartbeat Waveform across the shield core
    final w = size.width;
    final h = size.height;
    final baseY = h * 0.50;
    final wavePath = Path()
      ..moveTo(w * 0.22, baseY)
      ..lineTo(w * 0.35, baseY)
      ..lineTo(w * 0.40, baseY - h * 0.065)
      ..lineTo(w * 0.45, baseY + h * 0.085)
      ..lineTo(w * 0.51, baseY - h * 0.165)
      ..lineTo(w * 0.57, baseY + h * 0.105)
      ..lineTo(w * 0.62, baseY - h * 0.03)
      ..lineTo(w * 0.66, baseY)
      ..lineTo(w * 0.78, baseY);

    final metrics = wavePath.computeMetrics().toList();
    if (metrics.isNotEmpty && waveformProgress > 0) {
      final metric = metrics.first;
      final drawnPath = metric.extractPath(0, metric.length * waveformProgress);

      // Glow under-stroke
      final waveGlowPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = compact ? 3.2 : 5.5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = HkBrandTokens.cyanElectric
            .withValues(alpha: 0.38 * (0.65 + 0.35 * pulseIntensity))
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, compact ? 2 : 4);
      canvas.drawPath(drawnPath, waveGlowPaint);

      // Crisp electric cyan core waveform
      final wavePaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = compact ? 1.8 : 2.8
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..shader = const LinearGradient(
          colors: [
            HkBrandTokens.tealAccent,
            HkBrandTokens.cyanSoft,
            Colors.white,
          ],
        ).createShader(Offset.zero & size);
      canvas.drawPath(drawnPath, wavePaint);

      // Leading luminous pulse node
      if (!compact) {
        final tangent = metric.getTangentForOffset(
          math.min(metric.length, metric.length * waveformProgress),
        );
        if (tangent != null) {
          final dotGlow = Paint()
            ..color = HkBrandTokens.cyanSoft.withValues(alpha: 0.55)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
          canvas.drawCircle(tangent.position, 4.5, dotGlow);
          canvas.drawCircle(
            tangent.position,
            2.3,
            Paint()..color = Colors.white,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ShieldEmblemPainter oldDelegate) {
    return oldDelegate.waveformProgress != waveformProgress ||
        oldDelegate.pulseIntensity != pulseIntensity ||
        oldDelegate.compact != compact;
  }
}
