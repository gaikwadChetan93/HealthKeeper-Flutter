import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_controller.dart';
import '../theme/hk_brand_tokens.dart';
import '../widgets/brand_shield_emblem.dart';
import '../widgets/midnight_atmosphere.dart';
import '../widgets/onboarding_controls.dart';

/// Shown while the app checks whether the person is still signed in.
/// The router moves on as soon as that is known without artificial delay.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _revealController;
  late final AnimationController _pulseController;
  bool _animationsDisabled = false;

  @override
  void initState() {
    super.initState();
    _revealController = AnimationController(
      duration: HkBrandTokens.splashRevealDuration,
      vsync: this,
    );
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 2600),
      vsync: this,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disabled = MediaQuery.disableAnimationsOf(context);
    _animationsDisabled = disabled;
    if (disabled) {
      _revealController.value = 1.0;
      _pulseController.stop();
      _pulseController.value = 0.6;
    } else {
      if (_revealController.status == AnimationStatus.dismissed) {
        _revealController.forward();
      }
      if (!_pulseController.isAnimating) {
        _pulseController.repeat(reverse: true);
      }
    }
  }

  @override
  void dispose() {
    _revealController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  double _interval(double begin, double end,
      [Curve curve = Curves.easeOutCubic]) {
    final t =
        ((_revealController.value - begin) / (end - begin)).clamp(0.0, 1.0);
    return curve.transform(t);
  }

  @override
  Widget build(BuildContext context) {
    final startupError = ref.watch(authProvider.select((s) => s.startupError));

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: HkBrandTokens.navyAbyss,
      ),
      child: Scaffold(
        backgroundColor: HkBrandTokens.navyAbyss,
        body: MidnightAtmosphere(
          glowAlignment: const Alignment(0, -0.18),
          child: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                padding:
                    const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight - 48,
                  ),
                  child: Center(
                    child: AnimatedBuilder(
                      animation: Listenable.merge([
                        _revealController,
                        _pulseController,
                      ]),
                      builder: (context, _) {
                        final emblemIn = _animationsDisabled
                            ? 1.0
                            : _interval(0.08, 0.62, Curves.easeOutBack);
                        final waveIn = _animationsDisabled
                            ? 1.0
                            : _interval(0.22, 0.78, Curves.easeInOutCubic);
                        final wordmarkIn =
                            _animationsDisabled ? 1.0 : _interval(0.45, 0.85);
                        final taglineIn =
                            _animationsDisabled ? 1.0 : _interval(0.64, 1.0);

                        return Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Opacity(
                              opacity: emblemIn.clamp(0.0, 1.0),
                              child: Transform.scale(
                                scale: 0.84 + 0.16 * emblemIn,
                                child: BrandShieldEmblem(
                                  size: 138,
                                  waveformProgress: waveIn,
                                  pulseIntensity: _pulseController.value,
                                ),
                              ),
                            ),
                            const SizedBox(height: 26),
                            Opacity(
                              opacity: wordmarkIn,
                              child: Transform.translate(
                                offset: Offset(0, 12 * (1 - wordmarkIn)),
                                child: Column(
                                  children: [
                                    Text(
                                      'Health Keeper',
                                      style: HkBrandTokens.brandWordmark,
                                      textAlign: TextAlign.center,
                                    ),
                                    const SizedBox(height: 10),
                                    Container(
                                      width: 44 * wordmarkIn,
                                      height: 2.5,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(2),
                                        gradient: HkBrandTokens.ctaGradient,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            Opacity(
                              opacity: taglineIn,
                              child: Transform.translate(
                                offset: Offset(0, 8 * (1 - taglineIn)),
                                child: Text(
                                  'Your Family\'s Health.\nAlways Within Reach.',
                                  style: HkBrandTokens.tagline,
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                            if (startupError != null) ...[
                              const SizedBox(height: 28),
                              _StartupErrorCard(
                                message: startupError,
                                onRetry: () =>
                                    ref.read(authProvider.notifier).restore(),
                              ),
                            ],
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StartupErrorCard extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _StartupErrorCard({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 320),
      child: OnboardingGlassCard(
        padding: const EdgeInsets.all(16),
        borderColor: HkBrandTokens.pulseCoral.withValues(alpha: 0.45),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: HkBrandTokens.cardMeta.copyWith(
                fontSize: 13,
                color: HkBrandTokens.textPrimary,
              ),
            ),
            const SizedBox(height: 14),
            Semantics(
              button: true,
              label: 'Try again',
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: HkBrandTokens.cyanSoft,
                  side: BorderSide(
                    color: HkBrandTokens.cyanElectric.withValues(alpha: 0.6),
                  ),
                  minimumSize: const Size(140, 48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Try again'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
