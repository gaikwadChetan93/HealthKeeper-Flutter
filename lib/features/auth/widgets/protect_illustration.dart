import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/hk_brand_tokens.dart';
import 'brand_shield_emblem.dart';
import 'onboarding_controls.dart';

/// Screen 3 (Protect) illustration:
/// Luminous 3D security shield vault surrounding family medical records, paired
/// with actual Health Keeper privacy controls: encrypted storage, JSON data
/// export, and full account deletion.
class ProtectIllustration extends StatelessWidget {
  final double entranceProgress;
  final double ambientProgress;

  const ProtectIllustration({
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
    final shieldIn = _stagger(0.0, 0.55);
    final docsIn = _stagger(0.24, 0.72);
    final controlsIn = _stagger(0.45, 0.95);
    final floatY = math.sin(ambientProgress * math.pi * 2) * 3.0;

    return Semantics(
      label:
          'Encrypted health record vault with privacy controls for export and deletion',
      image: true,
      child: MediaQuery.withNoTextScaling(
        child: FittedBox(
          fit: BoxFit.contain,
          child: SizedBox(
            width: 324,
            height: 278,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // Concentric vault lock rings & secure link vectors
                Positioned.fill(
                  child: CustomPaint(
                    painter: _ProtectVaultPainter(
                      progress: entranceProgress,
                      pulse: ambientProgress,
                    ),
                  ),
                ),

                // Layered protected document card tucked behind shield left
                Positioned(
                  left: 16,
                  top: 52 + floatY * 0.7,
                  child: Opacity(
                    opacity: docsIn,
                    child: Transform.translate(
                      offset: Offset(-12 * (1 - docsIn), 0),
                      child: Transform.rotate(
                        angle: -0.07,
                        child: OnboardingGlassCard(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 10,
                          ),
                          borderColor:
                              HkBrandTokens.cyanSoft.withValues(alpha: 0.30),
                          radius: 15,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.description_rounded,
                                size: 16,
                                color: HkBrandTokens.cyanSoft,
                              ),
                              const SizedBox(height: 6),
                              Container(
                                width: 56,
                                height: 5,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(4),
                                  color: HkBrandTokens.textPrimary
                                      .withValues(alpha: 0.75),
                                ),
                              ),
                              const SizedBox(height: 5),
                              Container(
                                width: 42,
                                height: 4,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(4),
                                  color: HkBrandTokens.textMuted
                                      .withValues(alpha: 0.55),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // Layered protected document card tucked behind shield right
                Positioned(
                  right: 16,
                  top: 54 - floatY * 0.7,
                  child: Opacity(
                    opacity: docsIn,
                    child: Transform.translate(
                      offset: Offset(12 * (1 - docsIn), 0),
                      child: Transform.rotate(
                        angle: 0.07,
                        child: OnboardingGlassCard(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 10,
                          ),
                          borderColor: HkBrandTokens.emeraldShield
                              .withValues(alpha: 0.34),
                          radius: 15,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.verified_user_rounded,
                                size: 16,
                                color: HkBrandTokens.emeraldShield,
                              ),
                              const SizedBox(height: 6),
                              Container(
                                width: 56,
                                height: 5,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(4),
                                  color: HkBrandTokens.textPrimary
                                      .withValues(alpha: 0.75),
                                ),
                              ),
                              const SizedBox(height: 5),
                              Container(
                                width: 38,
                                height: 4,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(4),
                                  color: HkBrandTokens.emeraldShield
                                      .withValues(alpha: 0.55),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // Central 3D Luminous Security Shield
                Positioned(
                  left: 96,
                  top: 26,
                  child: Opacity(
                    opacity: shieldIn,
                    child: Transform.scale(
                      scale: 0.8 + 0.2 * shieldIn,
                      child: BrandShieldEmblem(
                        size: 132,
                        waveformProgress: shieldIn,
                        pulseIntensity: ambientProgress,
                      ),
                    ),
                  ),
                ),

                // Bottom row of actual user-control capability pills
                Positioned(
                  left: 8,
                  right: 8,
                  bottom: 14,
                  child: Opacity(
                    opacity: controlsIn,
                    child: Transform.translate(
                      offset: Offset(0, 14 * (1 - controlsIn)),
                      child: const Row(
                        children: [
                          Expanded(
                            child: _ControlNodePill(
                              icon: Icons.lock_rounded,
                              label: 'Encrypted',
                              accent: HkBrandTokens.cyanElectric,
                            ),
                          ),
                          SizedBox(width: 6),
                          Expanded(
                            child: _ControlNodePill(
                              icon: Icons.download_rounded,
                              label: 'JSON Export',
                              accent: HkBrandTokens.tealAccent,
                            ),
                          ),
                          SizedBox(width: 6),
                          Expanded(
                            child: _ControlNodePill(
                              icon: Icons.delete_sweep_rounded,
                              label: 'Full Delete',
                              accent: HkBrandTokens.emeraldShield,
                            ),
                          ),
                        ],
                      ),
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

class _ControlNodePill extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color accent;

  const _ControlNodePill({
    required this.icon,
    required this.label,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return OnboardingGlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      borderColor: accent.withValues(alpha: 0.42),
      radius: 14,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: accent),
            const SizedBox(width: 5),
            Text(
              label,
              style: HkBrandTokens.cardMeta.copyWith(
                color: HkBrandTokens.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProtectVaultPainter extends CustomPainter {
  final double progress;
  final double pulse;

  _ProtectVaultPainter({required this.progress, required this.pulse});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, 92);

    // Outer dashed security perimeter arc
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = HkBrandTokens.emeraldShield.withValues(alpha: 0.25 * progress);

    const radius = 86.0;
    const segments = 24;
    const step = (math.pi * 2) / segments;
    final rotation = pulse * math.pi * 0.25;
    for (var i = 0; i < segments; i++) {
      if (i.isEven) {
        canvas.drawArc(
          Rect.fromCircle(center: center, radius: radius),
          rotation + i * step,
          step * 0.58,
          false,
          ringPaint,
        );
      }
    }

    // Inner glowing vault halo
    final haloPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          HkBrandTokens.emeraldShield.withValues(alpha: 0.16 * progress),
          HkBrandTokens.cyanElectric.withValues(alpha: 0.08 * progress),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: 112));
    canvas.drawCircle(center, 112, haloPaint);

    // Connecting lines from shield base to the 3 control pills
    final linkPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = HkBrandTokens.cyanSoft.withValues(alpha: 0.26 * progress);
    final shieldBase = Offset(size.width / 2, 152);
    for (final x in [56.0, size.width / 2, size.width - 56.0]) {
      final end = Offset.lerp(shieldBase, Offset(x, 224), progress)!;
      canvas.drawLine(shieldBase, end, linkPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _ProtectVaultPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.pulse != pulse;
  }
}
