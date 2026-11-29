import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/hk_brand_tokens.dart';
import 'onboarding_controls.dart';

/// Screen 2 (Monitor) illustration:
/// Futuristic layered vitals HUD displaying actual Health Keeper metrics
/// (Heart Rate, Blood Pressure, SpO2) with an animated ECG waveform and
/// trend curve. Represents logged vitals & history without implying wearables.
class MonitorIllustration extends StatelessWidget {
  final double entranceProgress;
  final double ambientProgress;

  const MonitorIllustration({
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
    final mainCardIn = _stagger(0.0, 0.52);
    final bpCardIn = _stagger(0.24, 0.76);
    final spo2CardIn = _stagger(0.38, 0.90);
    final waveDraw = _stagger(0.18, 0.86);
    final floatOffset = math.sin(ambientProgress * math.pi * 2) * 2.5;

    return Semantics(
      label:
          'Heart rate, blood pressure, and oxygen saturation vitals trend cards',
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
                // Main elevated Heart Rate & Trend Card
                Positioned(
                  left: 12,
                  right: 12,
                  top: 12 + floatOffset * 0.4,
                  child: Opacity(
                    opacity: 0.35 + 0.65 * mainCardIn,
                    child: Transform.translate(
                      offset: Offset(0, 12 * (1 - mainCardIn)),
                      child: OnboardingGlassCard(
                        padding: const EdgeInsets.all(15),
                        radius: 22,
                        borderColor:
                            HkBrandTokens.cyanElectric.withValues(alpha: 0.42),
                        shadows: [
                          BoxShadow(
                            color: HkBrandTokens.cyanElectric
                                .withValues(alpha: 0.14),
                            blurRadius: 32,
                            spreadRadius: -6,
                            offset: const Offset(0, 14),
                          ),
                        ],
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 32,
                                  height: 32,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),
                                    color: HkBrandTokens.pulseCoral
                                        .withValues(alpha: 0.16),
                                  ),
                                  child: const Icon(
                                    Icons.monitor_heart_rounded,
                                    size: 18,
                                    color: HkBrandTokens.pulseCoral,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'HEART RATE',
                                        style: HkBrandTokens.eyebrow.copyWith(
                                          fontSize: 9.5,
                                          color: HkBrandTokens.textMuted,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      Text(
                                        'Resting · Logged today',
                                        style: HkBrandTokens.cardMeta,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(
                                        HkBrandTokens.radiusPill),
                                    color: HkBrandTokens.emeraldShield
                                        .withValues(alpha: 0.16),
                                    border: Border.all(
                                      color: HkBrandTokens.emeraldShield
                                          .withValues(alpha: 0.45),
                                    ),
                                  ),
                                  child: Text(
                                    'Normal',
                                    style: HkBrandTokens.cardMeta.copyWith(
                                      color: HkBrandTokens.emeraldShield,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 11),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.baseline,
                              textBaseline: TextBaseline.alphabetic,
                              children: [
                                Text('72', style: HkBrandTokens.metricValue),
                                const SizedBox(width: 5),
                                Text(
                                  'bpm',
                                  style: HkBrandTokens.cardMeta.copyWith(
                                    fontSize: 12,
                                    color: HkBrandTokens.cyanSoft,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    '7-day avg 74 bpm',
                                    style: HkBrandTokens.cardMeta,
                                    textAlign: TextAlign.end,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 11),
                            SizedBox(
                              height: 62,
                              width: double.infinity,
                              child: CustomPaint(
                                painter: _VitalsWaveAndTrendPainter(
                                  drawProgress: waveDraw,
                                  pulse: ambientProgress,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // Non-overlapping side-by-side Blood Pressure & SpO2 cards
                Positioned(
                  left: 12,
                  right: 12,
                  bottom: 10,
                  child: Row(
                    children: [
                      Expanded(
                        child: Opacity(
                          opacity: bpCardIn,
                          child: Transform.translate(
                            offset: Offset(
                              -10 * (1 - bpCardIn),
                              12 * (1 - bpCardIn) - floatOffset * 0.45,
                            ),
                            child: const _VitalMiniCard(
                              icon: Icons.favorite_rounded,
                              label: 'BLOOD PRESSURE',
                              value: '118 / 76 mmHg',
                              accent: HkBrandTokens.pulseCoral,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Opacity(
                          opacity: spo2CardIn,
                          child: Transform.translate(
                            offset: Offset(
                              10 * (1 - spo2CardIn),
                              12 * (1 - spo2CardIn) + floatOffset * 0.45,
                            ),
                            child: const _VitalMiniCard(
                              icon: Icons.air_rounded,
                              label: 'OXYGEN · SPO2',
                              value: '98% · Optimal',
                              accent: HkBrandTokens.tealAccent,
                            ),
                          ),
                        ),
                      ),
                    ],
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

class _VitalMiniCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color accent;

  const _VitalMiniCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return OnboardingGlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      borderColor: accent.withValues(alpha: 0.38),
      radius: 17,
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: accent.withValues(alpha: 0.16),
            ),
            child: Icon(icon, size: 16, color: accent),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    style: HkBrandTokens.eyebrow.copyWith(
                      fontSize: 8.0,
                      letterSpacing: 0.8,
                      color: accent,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: HkBrandTokens.cardTitle.copyWith(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _VitalsWaveAndTrendPainter extends CustomPainter {
  final double drawProgress;
  final double pulse;

  _VitalsWaveAndTrendPainter({
    required this.drawProgress,
    required this.pulse,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final gridPaint = Paint()
      ..color = HkBrandTokens.cyanSoft.withValues(alpha: 0.08)
      ..strokeWidth = 1;
    canvas.drawLine(Offset(0, h * 0.25), Offset(w, h * 0.25), gridPaint);
    canvas.drawLine(Offset(0, h * 0.65), Offset(w, h * 0.65), gridPaint);

    final midY = h * 0.56;
    final path = Path()
      ..moveTo(0, midY)
      ..lineTo(w * 0.12, midY)
      ..lineTo(w * 0.17, midY - h * 0.14)
      ..lineTo(w * 0.21, midY + h * 0.18)
      ..lineTo(w * 0.26, midY - h * 0.42)
      ..lineTo(w * 0.31, midY + h * 0.24)
      ..lineTo(w * 0.36, midY)
      ..lineTo(w * 0.54, midY - h * 0.03)
      ..lineTo(w * 0.59, midY - h * 0.18)
      ..lineTo(w * 0.63, midY + h * 0.20)
      ..lineTo(w * 0.68, midY - h * 0.44)
      ..lineTo(w * 0.73, midY + h * 0.22)
      ..lineTo(w * 0.78, midY)
      ..lineTo(w * 0.98, midY - h * 0.04);

    final metrics = path.computeMetrics().toList();
    if (metrics.isEmpty || drawProgress <= 0) return;

    final metric = metrics.first;
    final drawn = metric.extractPath(0, metric.length * drawProgress);

    final fillPath = Path.from(drawn)
      ..lineTo(w * drawProgress, h)
      ..lineTo(0, h)
      ..close();
    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          HkBrandTokens.cyanElectric.withValues(alpha: 0.22),
          HkBrandTokens.cyanElectric.withValues(alpha: 0.0),
        ],
      ).createShader(Offset.zero & size);
    canvas.drawPath(fillPath, fillPaint);

    final glowPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = HkBrandTokens.cyanElectric.withValues(alpha: 0.32)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawPath(drawn, glowPaint);

    final linePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..shader = const LinearGradient(
        colors: [
          HkBrandTokens.tealAccent,
          HkBrandTokens.cyanSoft,
          HkBrandTokens.pulseCoral,
        ],
      ).createShader(Offset.zero & size);
    canvas.drawPath(drawn, linePaint);

    final beaconOffset =
        (pulse * metric.length).clamp(0.0, metric.length * drawProgress);
    final tangent = metric.getTangentForOffset(beaconOffset);
    if (tangent != null) {
      canvas.drawCircle(
        tangent.position,
        5,
        Paint()
          ..color = HkBrandTokens.cyanSoft.withValues(alpha: 0.45)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      );
      canvas.drawCircle(tangent.position, 2.5, Paint()..color = Colors.white);
    }
  }

  @override
  bool shouldRepaint(covariant _VitalsWaveAndTrendPainter oldDelegate) {
    return oldDelegate.drawProgress != drawProgress ||
        oldDelegate.pulse != pulse;
  }
}
