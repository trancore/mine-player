import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/widgets/playback_lifecycle_wrapper.dart';
import 'features/settings/app_settings_provider.dart';
import 'router/app_router.dart';

class MinePlayerApp extends ConsumerWidget {
  const MinePlayerApp({super.key});

  static ThemeData _theme(Brightness brightness) {
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF1565C0),
        brightness: brightness,
      ),
      useMaterial3: true,
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      listTileTheme: const ListTileThemeData(
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final appSettings = ref.watch(appSettingsProvider);

    return PlaybackLifecycleWrapper(
      child: MaterialApp.router(
        title: 'MinePlayer',
        theme: _theme(Brightness.light),
        darkTheme: _theme(Brightness.dark),
        themeMode: appSettings.themeMode,
        routerConfig: router,
      ),
    );
  }
}
