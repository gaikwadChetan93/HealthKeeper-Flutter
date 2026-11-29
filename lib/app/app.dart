import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/security/lock_screen.dart';
import '../core/state/theme_provider.dart';
import '../features/auth/theme/hk_brand_tokens.dart';
import 'route_constants.dart';
import 'router.dart';
import 'theme/app_colors.dart';
import 'theme/app_theme.dart';

class HealthKeeperApp extends ConsumerWidget {
  const HealthKeeperApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      title: 'Health Keeper',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      routerConfig: router,
      // Android draws apps edge-to-edge behind its navigation buttons. Keep every
      // screen, sheet and dialog above them; match the strip and status bar
      // icon contrast to the active page.
      builder: (context, child) => ListenableBuilder(
        listenable: router.routeInformationProvider,
        builder: (context, _) {
          final path = router.routeInformationProvider.value.uri.path;
          final isDarkIntro = path == Routes.splash || path == Routes.welcome;
          final stripColor =
              isDarkIntro ? HkBrandTokens.navyAbyss : AppColors.surface;
          final overlayStyle = isDarkIntro
              ? SystemUiOverlayStyle.light.copyWith(
                  statusBarColor: Colors.transparent,
                  systemNavigationBarColor: HkBrandTokens.navyAbyss,
                  systemNavigationBarIconBrightness: Brightness.light,
                )
              : SystemUiOverlayStyle.dark.copyWith(
                  statusBarColor: Colors.transparent,
                  statusBarIconBrightness: Brightness.dark,
                  statusBarBrightness: Brightness.light,
                  systemNavigationBarColor: AppColors.surface,
                  systemNavigationBarIconBrightness: Brightness.dark,
                );
          return AnnotatedRegion<SystemUiOverlayStyle>(
            value: overlayStyle,
            child: ColoredBox(
              color: stripColor,
              child: SafeArea(top: false, child: AppLockGate(child: child!)),
            ),
          );
        },
      ),
    );
  }
}
