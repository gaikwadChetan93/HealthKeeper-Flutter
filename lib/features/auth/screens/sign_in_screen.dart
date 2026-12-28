import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_dimens.dart';
import '../../../app/theme/app_shadows.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/api/api_config.dart';
import '../../../core/auth/auth_controller.dart';
import '../../../core/auth/google_auth.dart';
import '../../../core/widgets/fill_or_scroll.dart';
import '../../../core/widgets/hk_card.dart';
import '../theme/hk_brand_tokens.dart';
import '../widgets/brand_shield_emblem.dart';
import '../widgets/dev_sign_in_sheet.dart';
import '../widgets/restore_account_dialog.dart';
import '../widgets/test_sign_in_sheet.dart';

/// Credential Manager-ready Google Sign-In screen bridging the dark brand
/// introduction into the light-first clinical experience.
class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  bool _isLoading = false;
  String? _authMessage;
  bool _isError = false;

  /// Google's account picker, then the API exchanges Google's ID token for
  /// Health Keeper's own tokens.
  Future<void> _googleSignIn() => _run(() async {
        final idToken = await GoogleAuth.signIn();
        if (idToken == null) return null; // closed the account picker
        return (restore) => ref
            .read(authProvider.notifier)
            .googleSignIn(idToken, restore: restore);
      });

  Future<void> _devSignIn() async {
    final r = await showDevSignInSheet(context);
    if (r == null || !mounted) return;
    await _run(() async => (restore) => ref
        .read(authProvider.notifier)
        .devSignIn(r.email, r.name, restore: restore));
  }

  Future<void> _testAccountSignIn() async {
    final r = await showTestSignInSheet(context);
    if (r == null || !mounted) return;
    await _run(() async => (restore) => ref
        .read(authProvider.notifier)
        .testAccountSignIn(r.username, r.password, restore: restore));
  }

  /// Shows progress and any error around a sign-in. [prepare] returns the
  /// call to make, or null if the person changed their mind.
  Future<void> _run(
      Future<Future<void> Function(bool restore)?> Function() prepare) async {
    setState(() {
      _isLoading = true;
      _authMessage = null;
      _isError = false;
    });
    try {
      final signIn = await prepare();
      if (signIn == null || !mounted) return;
      await signInWithRestore(context, signIn);
    } catch (e) {
      if (mounted) {
        setState(() {
          _authMessage = '$e';
          _isError = true;
        });
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showPrivacySummary() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (c) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Privacy & Storage Summary',
                style: AppTypography.detailTitle,
              ),
              const SizedBox(height: 12),
              Text(
                '• Health records you add are stored encrypted on Health Keeper’s '
                'servers so they remain accessible across your devices.\n'
                '• Only your session refresh token is kept locally in Android’s '
                'secure keystore.\n'
                '• Your family’s health information is never sold or shared for '
                'advertising, and you can delete your account anytime.',
                style: AppTypography.body,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.pop(c),
                  child: const Text('Got it'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final extra = switch (ApiConfig.signInExtra) {
      SignInExtra.none => null,
      SignInExtra.developer => (
          label: 'Developer sign-in (local server)',
          icon: Icons.terminal_rounded,
          onTap: _devSignIn,
        ),
      SignInExtra.testAccount => (
          label: 'Test account sign-in',
          icon: Icons.password_rounded,
          onTap: _testAccountSignIn,
        ),
    };
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: FillOrScroll(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimens.spacingXL,
              vertical: AppDimens.spacingL,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 12),
                _BrandHeroCard(),
                const SizedBox(height: 28),
                Text(
                  'Your Family\'s Health,\nOne Secure Space.',
                  style: AppTypography.heroTitle,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                Text(
                  'Access and organise your family\'s medical records whenever you need them.',
                  style: AppTypography.body,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                _TrustHighlights(),
                if (_authMessage != null) ...[
                  const SizedBox(height: 18),
                  _StatusBanner(
                    message: _authMessage!,
                    isError: _isError,
                    onRetry: _isError ? extra?.onTap : null,
                  ),
                ],
                const Spacer(),
                const SizedBox(height: 24),
                _GoogleSignInButton(
                  loading: _isLoading,
                  onPressed: _isLoading ? null : _googleSignIn,
                ),
                if (extra != null) ...[
                  const SizedBox(height: 12),
                  Center(
                    child: TextButton.icon(
                      onPressed: _isLoading ? null : extra.onTap,
                      icon: _isLoading
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Icon(extra.icon, size: 18),
                      label: Text(
                        _isLoading ? 'Signing in…' : extra.label,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Center(
                  child: TextButton(
                    onPressed: _showPrivacySummary,
                    child: Text(
                      'How we protect your data & Privacy summary',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                      textAlign: TextAlign.center,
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

class _BrandHeroCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
      decoration: BoxDecoration(
        gradient: AppColors.brandHeaderGradient,
        borderRadius: BorderRadius.circular(AppDimens.radiusCardL),
        boxShadow: AppShadows.cardLarge,
      ),
      child: Row(
        children: [
          const BrandShieldEmblem(
            size: 62,
            waveformProgress: 1.0,
            compact: true,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'HEALTH KEEPER',
                  style: HkBrandTokens.eyebrow.copyWith(
                    color: HkBrandTokens.cyanSoft,
                    fontSize: 10.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Family Health Vault',
                  style: AppTypography.sectionTitle.copyWith(
                    color: AppColors.onPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Encrypted storage · Google Sign-In',
                  style: AppTypography.caption.copyWith(
                    color: HkBrandTokens.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TrustHighlights extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const HkCard(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      showShadow: false,
      child: Column(
        children: [
          _TrustRow(
            icon: Icons.verified_user_outlined,
            title: 'Private by default',
            subtitle: 'Records are never sold or shared for ads.',
          ),
          Divider(height: 18),
          _TrustRow(
            icon: Icons.devices_outlined,
            title: 'Available if you switch phones',
            subtitle: 'Sign in with Google to access your family records.',
          ),
        ],
      ),
    );
  }
}

class _TrustRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _TrustRow({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.primaryContainer,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 19, color: AppColors.primary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: AppTypography.cardTitle.copyWith(fontSize: 13.5)),
              Text(subtitle, style: AppTypography.caption),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatusBanner extends StatelessWidget {
  final String message;
  final bool isError;
  final VoidCallback? onRetry;

  const _StatusBanner({
    required this.message,
    required this.isError,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final bg = isError ? AppColors.errorBg : AppColors.blueSoft;
    final border = isError ? AppColors.errorBorder : const Color(0xFFBFDBFE);
    final fg = isError ? AppColors.error : AppColors.navy;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppDimens.radiusTileS),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                isError
                    ? Icons.error_outline_rounded
                    : Icons.info_outline_rounded,
                size: 18,
                color: fg,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: AppTypography.bodySecondary.copyWith(color: fg),
                ),
              ),
            ],
          ),
          if (onRetry != null) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: onRetry,
                child: const Text('Try again'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Official Google Identity-compliant Sign in with Google button (pure white
/// surface, hairline outline, 4-color Google "G" mark, 52dp touch target).
class _GoogleSignInButton extends StatelessWidget {
  final bool loading;
  final VoidCallback? onPressed;

  const _GoogleSignInButton({required this.loading, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Sign in with Google',
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusTileS),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(AppDimens.radiusTileS),
          child: Container(
            constraints: const BoxConstraints(minHeight: 54),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppDimens.radiusTileS),
              border: Border.all(color: const Color(0xFFCBD5E1)),
              boxShadow: AppShadows.card,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (loading)
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2.2),
                  )
                else
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CustomPaint(painter: _GoogleGPainter()),
                  ),
                const SizedBox(width: 12),
                Flexible(
                  child: Text(
                    'Sign in with Google',
                    style: AppTypography.button.copyWith(
                      color: const Color(0xFF1F2937),
                      fontSize: 15,
                    ),
                    overflow: TextOverflow.ellipsis,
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

class _GoogleGPainter extends CustomPainter {
  const _GoogleGPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width * 0.44;
    final stroke = size.width * 0.19;

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.butt;

    final rect = Rect.fromCircle(center: c, radius: r);
    // Red (top-left to top-right)
    paint.color = const Color(0xFFEA4335);
    canvas.drawArc(rect, -2.55, 1.85, false, paint);
    // Yellow (left)
    paint.color = const Color(0xFFFBBC05);
    canvas.drawArc(rect, 2.35, 1.4, false, paint);
    // Green (bottom)
    paint.color = const Color(0xFF34A853);
    canvas.drawArc(rect, 0.72, 1.65, false, paint);
    // Blue (right arc + bar)
    paint.color = const Color(0xFF4285F4);
    canvas.drawArc(rect, -0.1, 0.85, false, paint);

    final barPaint = Paint()
      ..color = const Color(0xFF4285F4)
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.butt;
    canvas.drawLine(
      Offset(c.dx, c.dy),
      Offset(c.dx + r + stroke * 0.35, c.dy),
      barPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
