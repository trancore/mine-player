import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mineplayer/core/providers/shared_preferences_provider.dart';
import 'package:mineplayer/features/settings/player_settings_provider.dart';
import 'package:mineplayer/features/settings/settings_screen.dart';

void main() {
  testWidgets('設定画面が表示される', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: const MaterialApp(home: SettingsScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('設定'), findsOneWidget);
    expect(find.text('MinePlayer'), findsOneWidget);
  });

  test('デフォルト再生速度は 1.0', () {
    expect(const PlayerSettings().defaultPlaybackRate, 1.0);
  });
}
