import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/playback_thresholds.dart';
import '../providers/shared_preferences_provider.dart';

final playbackProgressRepositoryProvider =
    Provider<PlaybackProgressRepository>((ref) {
  return PlaybackProgressRepository(ref.watch(sharedPreferencesProvider));
});

/// 動画ごとの再生位置を永続化する。
class PlaybackProgressRepository {
  PlaybackProgressRepository(this._prefs);

  final SharedPreferences _prefs;
  static const _keyPrefix = 'playback_position_ms_';

  Future<Duration?> getPosition(String videoId) async {
    final ms = _prefs.getInt('$_keyPrefix$videoId');
    if (ms == null || ms <= 0) {
      return null;
    }
    return Duration(milliseconds: ms);
  }

  Map<String, Duration> getAllPositions() {
    final result = <String, Duration>{};
    for (final key in _prefs.getKeys()) {
      if (!key.startsWith(_keyPrefix)) {
        continue;
      }
      final ms = _prefs.getInt(key);
      if (ms == null || ms <= 0) {
        continue;
      }
      result[key.substring(_keyPrefix.length)] = Duration(milliseconds: ms);
    }
    return result;
  }

  Future<void> savePosition(String videoId, Duration position) async {
    await _prefs.setInt('$_keyPrefix$videoId', position.inMilliseconds);
  }

  Future<bool> isWatched(String videoId, Duration totalDuration) async {
    final pos = await getPosition(videoId);
    if (pos == null) {
      return false;
    }
    return PlaybackThresholds.isWatched(pos, totalDuration);
  }

  Future<bool> isInProgress(String videoId, Duration totalDuration) async {
    final pos = await getPosition(videoId);
    if (pos == null) {
      return false;
    }
    return PlaybackThresholds.isInProgress(pos, totalDuration);
  }

  Future<void> clearPosition(String videoId) async {
    await _prefs.remove('$_keyPrefix$videoId');
  }
}
