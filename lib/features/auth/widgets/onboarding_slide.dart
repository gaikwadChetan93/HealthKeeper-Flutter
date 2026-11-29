import 'package:flutter/material.dart';

import '../theme/hk_brand_tokens.dart';
import 'monitor_illustration.dart';
import 'organise_illustration.dart';
import 'protect_illustration.dart';

enum OnboardingStep { organise, monitor, protect }

class OnboardingPageSpec {
  final OnboardingStep step;
  final String eyebrow;
  final String headline;
  final String body;
  final String ctaLabel;
  final Color primaryGlow;
  final Color secondaryGlow;

  const OnboardingPageSpec({
    required this.step,
    required this.eyebrow,
    required this.headline,
    required this.body,
    required this.ctaLabel,
    required this.primaryGlow,
    required this.secondaryGlow,
  });
}

const onboardingPages = <OnboardingPageSpec>[
  OnboardingPageSpec(
    step: OnboardingStep.organise,
    eyebrow: '01 · ORGANISE',
    headline: 'Your Family\'s Health,\nAll in One Place.',
    body:
        'Keep medical records, prescriptions, reports and health history organised for everyone you care about.',
    ctaLabel: 'Continue',
    primaryGlow: HkBrandTokens.cyanElectric,
    secondaryGlow: HkBrandTokens.blueDeep,
  ),
  OnboardingPageSpec(
    step: OnboardingStep.monitor,
    eyebrow: '02 · MONITOR',
    headline: 'Stay Connected\nto Your Health.',
    body:
        'Track important health vitals and keep your family\'s health history within easy reach.',
    ctaLabel: 'Continue',
    primaryGlow: HkBrandTokens.pulseCoral,
    secondaryGlow: HkBrandTokens.tealDeep,
  ),
  OnboardingPageSpec(
    step: OnboardingStep.protect,
    eyebrow: '03 · PROTECT',
    headline: 'Your Health Data.\nYour Control.',
    body:
        'Records stay encrypted on Health Keeper, never sold, and can be exported or deleted whenever you choose.',
    ctaLabel: 'Get Started',
    primaryGlow: HkBrandTokens.emeraldShield,
    secondaryGlow: HkBrandTokens.tealDeep,
  ),
];

/// Individual page view inside the onboarding carousel.
/// Adapts gracefully across compact phones, large screens, and elevated
/// accessibility font scales without clipping or overlapping.
class OnboardingSlide extends StatefulWidget {
  final OnboardingPageSpec spec;
  final bool isActive;
  final double ambientProgress;

  const OnboardingSlide({
    super.key,
    required this.spec,
    required this.isActive,
    required this.ambientProgress,
  });

  @override
  State<OnboardingSlide> createState() => _OnboardingSlideState();
}

class _OnboardingSlideState extends State<OnboardingSlide>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entranceController;
  bool _animationsDisabled = false;

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 620),
    );
    _entranceController.forward();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _animationsDisabled = MediaQuery.disableAnimationsOf(context);
    if (_animationsDisabled) {
      _entranceController.value = 1.0;
    }
  }

  @override
  void didUpdateWidget(covariant OnboardingSlide oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !oldWidget.isActive) {
      if (_animationsDisabled) {
        _entranceController.value = 1.0;
      } else {
        _entranceController.forward(from: 0.15);
      }
    }
  }

  @override
  void dispose() {
    _entranceController.dispose();
    super.dispose();
  }

  Widget _buildIllustration(double entrance) {
    final ambient = _animationsDisabled ? 0.25 : widget.ambientProgress;
    return switch (widget.spec.step) {
      OnboardingStep.organise => OrganiseIllustration(
          entranceProgress: entrance,
          ambientProgress: ambient,
        ),
      OnboardingStep.monitor => MonitorIllustration(
          entranceProgress: entrance,
          ambientProgress: ambient,
        ),
      OnboardingStep.protect => ProtectIllustration(
          entranceProgress: entrance,
          ambientProgress: ambient,
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final textScale = MediaQuery.textScalerOf(context).scale(14) / 14;

    return LayoutBuilder(
      builder: (context, constraints) {
        final compactHeight = constraints.maxHeight < 520 || textScale > 1.15;
        final narrowWidth = constraints.maxWidth < 380;

        return AnimatedBuilder(
          animation: _entranceController,
          builder: (context, _) {
            final entrance =
                _animationsDisabled ? 1.0 : _entranceController.value;
            final textProgress = Curves.easeOutCubic.transform(
              ((entrance - 0.08) / 0.62).clamp(0.0, 1.0),
            );

            final copyBlock = Opacity(
              opacity: 0.35 + 0.65 * textProgress,
              child: Transform.translate(
                offset: Offset(0, 10 * (1 - textProgress)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        borderRadius:
                            BorderRadius.circular(HkBrandTokens.radiusPill),
                        color: widget.spec.primaryGlow.withValues(alpha: 0.14),
                        border: Border.all(
                          color:
                              widget.spec.primaryGlow.withValues(alpha: 0.36),
                        ),
                      ),
                      child: Text(
                        widget.spec.eyebrow,
                        style: HkBrandTokens.eyebrow.copyWith(
                          color: widget.spec.primaryGlow,
                        ),
                      ),
                    ),
                    SizedBox(height: compactHeight ? 10 : 14),
                    Text(
                      widget.spec.headline,
                      style: HkBrandTokens.onboardingHeadline.copyWith(
                        fontSize: narrowWidth ? 24 : 27,
                      ),
                    ),
                    SizedBox(height: compactHeight ? 8 : 12),
                    Text(
                      widget.spec.body,
                      style: HkBrandTokens.onboardingBody.copyWith(
                        fontSize: compactHeight ? 14 : 15,
                      ),
                    ),
                  ],
                ),
              ),
            );

            if (compactHeight) {
              return SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: SizedBox(
                        height: 196,
                        child: _buildIllustration(entrance),
                      ),
                    ),
                    const SizedBox(height: 10),
                    copyBlock,
                    const SizedBox(height: 12),
                  ],
                ),
              );
            }

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 11,
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: 340,
                          maxHeight: 292,
                        ),
                        child: _buildIllustration(entrance),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  copyBlock,
                  const SizedBox(height: 8),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
