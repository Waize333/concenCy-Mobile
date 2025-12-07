import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'common/theme/app_theme.dart';
import 'providers.dart';
import 'screens/main_screen.dart';
import 'features/timer/screens/timer_screen.dart';
import 'features/stats/screens/stats_screen.dart';
import 'features/settings/screens/settings_screen.dart';

class ConcenCyApp extends ConsumerWidget {
  const ConcenCyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final themeColor = ref.watch(themeColorProvider);

    return MaterialApp(
      title: 'ConcenCy',
      theme: buildAppTheme(themeColor),
      darkTheme: buildDarkTheme(themeColor),
      themeMode: themeMode,
      home: const MainScreen(),
      routes: {
        StatsScreen.routeName: (_) => const StatsScreen(),
        SettingsScreen.routeName: (_) => const SettingsScreen(),
      },
    );
  }
}
