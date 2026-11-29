import 'package:flutter/material.dart';

import '../theme/hk_brand_tokens.dart';

/// Animated pill pagination indicator for the 3-screen onboarding journey.
class OnboardingPageIndicator extends StatelessWidget {
  final int count;
  final int currentIndex;
  final ValueChanged<int>? onTapDot;

  const OnboardingPageIndicator({
    super.key,
    required this.count,
    required this.currentIndex,
    this.onTapDot,
  });

  @override
  Widget build(BuildContext context) {
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    return Semantics(
      label: 'Step ${currentIndex + 1} of $count',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(count, (index) {
          final active = index == currentIndex;
          return GestureDetector(
            onTap: onTapDot != null ? () => onTapDot!(index) : null,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
              child: AnimatedContainer(
                duration: disableAnimations
                    ? Duration.zero
                    : HkBrandTokens.pageTransitionDuration,
                curve: HkBrandTokens.smoothEase,
                width: active ? 28 : 8,
                height: 8,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(HkBrandTokens.radiusPill),
                  gradient: active ? HkBrandTokens.ctaGradient : null,
                  color: active
                      ? null
                      : HkBrandTokens.textMuted.withValues(alpha: 0.35),
                  boxShadow: active
                      ? [
                          BoxShadow(
                            color: HkBrandTokens.cyanElectric
                                .withValues(alpha: 0.42),
                            blurRadius: 10,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

/// Primary gradient CTA button with responsive press-scale feedback.
class OnboardingCtaButton extends StatefulWidget {
  final String label;
  final VoidCallback onPressed;
  final IconData? trailingIcon;

  const OnboardingCtaButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.trailingIcon = Icons.arrow_forward_rounded,
  });

  @override
  State<OnboardingCtaButton> createState() => _OnboardingCtaButtonState();
}

class _OnboardingCtaButtonState extends State<OnboardingCtaButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    return Semantics(
      button: true,
      label: widget.label,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: widget.onPressed,
        child: AnimatedScale(
          scale: _pressed && !disableAnimations ? 0.97 : 1.0,
          duration: HkBrandTokens.microInteractionDuration,
          curve: Curves.easeOut,
          child: Container(
            constraints: const BoxConstraints(minHeight: 54),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 15),
            decoration: BoxDecoration(
              gradient: HkBrandTokens.ctaGradient,
              borderRadius: BorderRadius.circular(HkBrandTokens.radiusCta),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.32),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: HkBrandTokens.cyanElectric.withValues(alpha: 0.32),
                  blurRadius: 20,
                  spreadRadius: -4,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    widget.label,
                    style: HkBrandTokens.ctaLabel,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (widget.trailingIcon != null) ...[
                  const SizedBox(width: 8),
                  Icon(
                    widget.trailingIcon,
                    size: 19,
                    color: HkBrandTokens.ctaInk,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Selective glassmorphism card surface shared across onboarding illustrations.
class OnboardingGlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color borderColor;
  final double radius;
  final List<BoxShadow>? shadows;

  const OnboardingGlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(12),
    this.borderColor = HkBrandTokens.glassBorder,
    this.radius = HkBrandTokens.radiusTile,
    this.shadows,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            HkBrandTokens.navySurface.withValues(alpha: 0.92),
            HkBrandTokens.navyDeep.withValues(alpha: 0.88),
          ],
        ),
        border: Border.all(color: borderColor, width: 1),
        boxShadow: shadows ??
            [
              BoxShadow(
                color: HkBrandTokens.navyAbyss.withValues(alpha: 0.65),
                blurRadius: 24,
                offset: const Offset(0, 12),
              ),
            ],
      ),
      child: child,
    );
  }
}
