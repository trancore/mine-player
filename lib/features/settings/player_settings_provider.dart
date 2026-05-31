import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers/shared_preferences_provider.dart';

final playerSettingsProvider =
    NotifierProvider<PlayerSettingsNotifier, PlayerSettings>(
  PlayerSettingsNotifier.new,
);

class PlayerSettings {
  const PlayerSettings({this.defaultPlaybackRate = 1.0});

  final double defaultPlaybackRate;
}

class PlayerSettingsNotifier extends Notifier<PlayerSettings> {
  static const _rateKey = 'default_playback_rate';

  @override
  PlayerSettings build() {
    _load();
    return const PlayerSettings();
  }

  Future<void> _load() async {
    final prefs = ref.read(sharedPreferencesProvider);
    final rate = prefs.getDouble(_rateKey) ?? 1.0;
    state = PlayerSettings(defaultPlaybackRate: rate);
  }

  Future<void> setDefaultPlaybackRate(double rate) async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setDouble(_rateKey, rate);
    state = PlayerSettings(defaultPlaybackRate: rate);
  }
}
