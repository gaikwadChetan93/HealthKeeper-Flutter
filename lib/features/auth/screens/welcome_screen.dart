import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../app/route_constants.dart';
import '../theme/hk_brand_tokens.dart';
import '../widgets/brand_shield_emblem.dart';
import '../widgets/midnight_atmosphere.dart';
import '../widgets/onboarding_controls.dart';
import '../widgets/onboarding_slide.dart';

/// Three-screen onboarding journey introducing Health Keeper's core pillars:
/// Organise -> Monitor -> Protect, leading seamlessly into Sign In.
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with SingleTickerProviderStateMixin {
  late final PageController _pageController;
  late final AnimationController _ambientController;
  int _currentPage = 0;
  bool _animationsDisabled = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 5200),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disabled = MediaQuery.disableAnimationsOf(context);
    _animationsDisabled = disabled;
    if (disabled) {
      _ambientController.stop();
      _ambientController.value = 0.25;
    } else if (!_ambientController.isAnimating) {
      _ambientController.repeat();
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    _ambientController.dispose();
    super.dispose();
  }

  void _goToPage(int index) {
    final target = index.clamp(0, onboardingPages.length - 1);
    if (_animationsDisabled) {
      _pageController.jumpToPage(target);
    } else {
      _pageController.animateToPage(
        target,
        duration: HkBrandTokens.pageTransitionDuration,
        curve: HkBrandTokens.smoothEase,
      );
    }
  }

  void _onPrimaryAction() {
    if (_currentPage < onboardingPages.length - 1) {
      _goToPage(_currentPage + 1);
    } else {
      context.go(Routes.signIn);
    }
  }

  void _onSkip() => context.go(Routes.signIn);

  @override
  Widget build(BuildContext context) {
    final activeSpec = onboardingPages[_currentPage];
    final isLastPage = _currentPage == onboardingPages.length - 1;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: HkBrandTokens.navyAbyss,
      ),
      child: Scaffold(
        backgroundColor: HkBrandTokens.navyAbyss,
        body: MidnightAtmosphere(
          primaryGlow: activeSpec.primaryGlow,
          secondaryGlow: activeSpec.secondaryGlow,
          glowAlignment: const Alignment(0, -0.35),
          child: SafeArea(
            child: Column(
              children: [
                _TopBrandBar(
                  showSkip: !isLastPage,
                  onSkip: _onSkip,
                ),
                Expanded(
                  child: AnimatedBuilder(
                    animation: _ambientController,
                    builder: (context, _) => PageView.builder(
                      controller: _pageController,
                      physics: const BouncingScrollPhysics(),
                      itemCount: onboardingPages.length,
                      onPageChanged: (index) =>
                          setState(() => _currentPage = index),
                      itemBuilder: (context, index) => OnboardingSlide(
                        spec: onboardingPages[index],
                        isActive: index == _currentPage,
                        ambientProgress: _ambientController.value,
                      ),
                    ),
                  ),
                ),
                _BottomNavigationBar(
                  currentPage: _currentPage,
                  totalPages: onboardingPages.length,
                  ctaLabel: activeSpec.ctaLabel,
                  showBack: _currentPage > 0,
                  onBack: () => _goToPage(_currentPage - 1),
                  onSelectPage: _goToPage,
                  onPrimaryAction: _onPrimaryAction,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TopBrandBar extends StatelessWidget {
  final bool showSkip;
  final VoidCallback onSkip;

  const _TopBrandBar({
    required this.showSkip,
    required this.onSkip,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 12, 4),
      child: Row(
        children: [
          const BrandShieldEmblem(
            size: 32,
            waveformProgress: 1.0,
            compact: true,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Health Keeper',
              style: HkBrandTokens.cardTitle.copyWith(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.2,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          AnimatedOpacity(
            opacity: showSkip ? 1.0 : 0.0,
            duration: HkBrandTokens.microInteractionDuration,
            child: IgnorePointer(
              ignoring: !showSkip,
              child: TextButton(
                onPressed: onSkip,
                style: TextButton.styleFrom(
                  foregroundColor: HkBrandTokens.textSecondary,
                  minimumSize: const Size(56, 48),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(HkBrandTokens.radiusPill),
                  ),
                ),
                child: Text(
                  'Skip',
                  style: HkBrandTokens.cardTitle.copyWith(
                    color: HkBrandTokens.textSecondary,
                    fontSize: 13.5,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomNavigationBar extends StatelessWidget {
  final int currentPage;
  final int totalPages;
  final String ctaLabel;
  final bool showBack;
  final VoidCallback onBack;
  final ValueChanged<int> onSelectPage;
  final VoidCallback onPrimaryAction;

  const _BottomNavigationBar({
    required this.currentPage,
    required this.totalPages,
    required this.ctaLabel,
    required this.showBack,
    required this.onBack,
    required this.onSelectPage,
    required this.onPrimaryAction,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          OnboardingPageIndicator(
            count: totalPages,
            currentIndex: currentPage,
            onTapDot: onSelectPage,
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              if (showBack) ...[
                Semantics(
                  button: true,
                  label: 'Previous screen',
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: onBack,
                      borderRadius:
                          BorderRadius.circular(HkBrandTokens.radiusCta),
                      child: Container(
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          color: HkBrandTokens.glassFill,
                          borderRadius:
                              BorderRadius.circular(HkBrandTokens.radiusCta),
                          border: Border.all(
                            color: HkBrandTokens.glassBorderSubtle,
                          ),
                        ),
                        child: const Icon(
                          Icons.arrow_back_rounded,
                          color: HkBrandTokens.textPrimary,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: OnboardingCtaButton(
                  label: ctaLabel,
                  onPressed: onPrimaryAction,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
