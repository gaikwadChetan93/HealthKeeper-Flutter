import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:health_keeper/core/api/api_client.dart';
import 'package:health_keeper/core/api/token_store.dart';
import 'package:health_keeper/core/auth/auth_controller.dart';
import 'package:health_keeper/features/auth/screens/splash_screen.dart';
import 'package:health_keeper/features/auth/screens/welcome_screen.dart';

class _FakeAuthController extends AuthController {
  int restoreCalls = 0;

  _FakeAuthController(AuthState initial)
      : super(
            ApiClient(baseUrl: 'http://localhost:8000', tokens: TokenStore())) {
    state = initial;
    restoreCalls = 0;
  }

  @override
  Future<void> restore() async {
    restoreCalls++;
  }
}

Future<void> _pumpFrames(WidgetTester tester, int totalMs) async {
  const step = 50;
  for (var elapsed = 0; elapsed < totalMs; elapsed += step) {
    await tester.pump(const Duration(milliseconds: step));
  }
}

Widget _wrapWithRouter(Widget child, {double textScale = 1.0}) {
  final router = GoRouter(
    initialLocation: '/test',
    routes: [
      GoRoute(path: '/test', builder: (_, __) => child),
      GoRoute(
        path: '/sign-in',
        builder: (_, __) =>
            const Scaffold(body: Center(child: Text('SignInTarget'))),
      ),
    ],
  );

  return MaterialApp.router(
    routerConfig: router,
    builder: (context, c) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: TextScaler.linear(textScale),
      ),
      child: c!,
    ),
  );
}

void main() {
  group('SplashScreen', () {
    testWidgets('renders brand name, tagline, and retry on startupError',
        (tester) async {
      final controller = _FakeAuthController(
        const AuthState(AuthStatus.starting,
            startupError: 'Network unavailable'),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [authProvider.overrideWith((_) => controller)],
          child: const MaterialApp(home: SplashScreen()),
        ),
      );
      await _pumpFrames(tester, 1300);

      expect(find.text('Health Keeper'), findsOneWidget);
      expect(find.text('Your Family\'s Health.\nAlways Within Reach.'),
          findsOneWidget);
      expect(find.text('Network unavailable'), findsOneWidget);

      await tester.tap(find.text('Try again'));
      await tester.pump();
      expect(controller.restoreCalls, 1);
    });

    testWidgets('respects reduced motion without throwing', (tester) async {
      final controller =
          _FakeAuthController(const AuthState(AuthStatus.starting));

      await tester.pumpWidget(
        ProviderScope(
          overrides: [authProvider.overrideWith((_) => controller)],
          child: const MediaQuery(
            data: MediaQueryData(disableAnimations: true, size: Size(360, 640)),
            child: MaterialApp(home: SplashScreen()),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Health Keeper'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('WelcomeScreen onboarding', () {
    testWidgets('navigates across Organise -> Monitor -> Protect -> Sign In',
        (tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_wrapWithRouter(const WelcomeScreen()));
      await _pumpFrames(tester, 600);

      // Screen 1: Organise
      expect(find.text('01 · ORGANISE'), findsOneWidget);
      expect(find.text('Your Family\'s Health,\nAll in One Place.'),
          findsOneWidget);
      expect(find.text('Skip'), findsOneWidget);

      // Next -> Screen 2: Monitor
      await tester.tap(find.text('Continue'));
      await _pumpFrames(tester, 700);
      expect(find.text('02 · MONITOR'), findsOneWidget);
      expect(find.text('Stay Connected\nto Your Health.'), findsOneWidget);

      // Back -> Screen 1
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await _pumpFrames(tester, 700);
      expect(find.text('01 · ORGANISE'), findsOneWidget);

      // Forward to Screen 3: Protect
      await tester.tap(find.text('Continue'));
      await _pumpFrames(tester, 700);
      await tester.tap(find.text('Continue'));
      await _pumpFrames(tester, 700);
      expect(find.text('03 · PROTECT'), findsOneWidget);
      expect(find.text('Your Health Data.\nYour Control.'), findsOneWidget);
      expect(find.text('Get Started'), findsOneWidget);

      // Get Started -> Sign In
      await tester.tap(find.text('Get Started'));
      await _pumpFrames(tester, 500);
      expect(find.text('SignInTarget'), findsOneWidget);
    });

    testWidgets('Skip jumps directly to Sign In', (tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_wrapWithRouter(const WelcomeScreen()));
      await _pumpFrames(tester, 600);

      await tester.tap(find.text('Skip'));
      await _pumpFrames(tester, 500);
      expect(find.text('SignInTarget'), findsOneWidget);
    });

    testWidgets(
        'renders without overflow on small, large, and scaled-text viewports',
        (tester) async {
      addTearDown(tester.view.reset);
      for (final cfg in [
        (const Size(360, 640), 1.0),
        (const Size(360, 640), 1.35),
        (const Size(600, 960), 1.2),
      ]) {
        tester.view.physicalSize = cfg.$1;
        tester.view.devicePixelRatio = 1.0;

        await tester.pumpWidget(
          _wrapWithRouter(const WelcomeScreen(), textScale: cfg.$2),
        );
        await _pumpFrames(tester, 600);
        expect(tester.takeException(), isNull,
            reason: 'Page 1 failed on ${cfg.$1} @ ${cfg.$2}x');

        await tester.tap(find.text('Continue'));
        await _pumpFrames(tester, 700);
        expect(tester.takeException(), isNull,
            reason: 'Page 2 failed on ${cfg.$1} @ ${cfg.$2}x');

        await tester.tap(find.text('Continue'));
        await _pumpFrames(tester, 700);
        expect(tester.takeException(), isNull,
            reason: 'Page 3 failed on ${cfg.$1} @ ${cfg.$2}x');
      }
    });
  });
}
