# To do

Known work that isn't scheduled yet. Add items as they come up; remove them when done.

## Dark mode

The app has a dark theme (`AppTheme.dark()`), but the redesigned screens use fixed
light-theme colours in places, so in dark mode they look broken: the page header
(`StandardAppHeader`) stays light, and Settings list titles (`SettingsItem`) are dark
text on a dark background. Until this is fixed the app is light only
(`ThemeModeNotifier` in `lib/core/state/theme_provider.dart` starts on `ThemeMode.light`).

To do:
- Make widgets take colours from `Theme.of(context).colorScheme` / `textTheme` instead of
  `AppColors` / `AppTypography` constants (search for `AppColors.`, `Colors.white`,
  `Colors.black` and fixed `TextStyle` colours).
- Check every screen in light and dark mode on a device.
- Switch back to following the phone (`ThemeMode.system`), and consider a setting to choose.
