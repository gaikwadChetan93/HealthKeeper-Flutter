import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/state/theme_provider.dart';

/// Light, dark, or follow the phone's setting.
const themeModeLabels = {
  ThemeMode.system: 'Same as phone',
  ThemeMode.light: 'Light',
  ThemeMode.dark: 'Dark',
};

Future<void> showAppearanceSheet(BuildContext context, WidgetRef ref) {
  return showModalBottomSheet<void>(
    context: context,
    builder: (c) => SafeArea(
      child: Consumer(builder: (c, ref, _) {
        final mode = ref.watch(themeModeProvider);
        return Column(mainAxisSize: MainAxisSize.min, children: [
          const ListTile(
            title: Text('Appearance'),
            subtitle: Text('Dark mode is easier on the eyes at night.'),
          ),
          RadioGroup<ThemeMode>(
            groupValue: mode,
            onChanged: (m) {
              if (m == null) return;
              ref.read(themeModeProvider.notifier).setThemeMode(m);
              Navigator.pop(c);
            },
            child: Column(children: [
              for (final e in themeModeLabels.entries)
                RadioListTile<ThemeMode>(value: e.key, title: Text(e.value)),
            ]),
          ),
        ]);
      }),
    ),
  );
}
