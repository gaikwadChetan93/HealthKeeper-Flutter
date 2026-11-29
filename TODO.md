# To do

Known work that isn't scheduled yet. Add items as they come up; remove them when done.

## Dark mode (decide with design first)

The app is light only by design for now: the redesign ("UI first draft", Nov 29) uses a
light-first navy and teal identity, with dark used only on the splash and welcome screens
(`ThemeModeNotifier` in `lib/core/state/theme_provider.dart` starts on `ThemeMode.light`).

If dark mode is wanted later:
- Agree the dark palette with design.
- Let the role colours in `AppColors` follow the active theme (a light and a dark value
  each), so the redesigned screens don't keep light colours in dark mode. An earlier
  attempt did this for the previous palette (commit c009a62, reverted).
- Check every screen in both modes, then offer Settings › Appearance (same as phone /
  light / dark).
