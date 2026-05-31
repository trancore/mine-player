import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../providers/shared_preferences_provider.dart';

final videoMetadataRepositoryProvider =
    Provider<VideoMetadataRepository>((ref) {
  return VideoMetadataRepository(ref.watch(sharedPreferencesProvider));
});

/// 動画の長さなどメタデータのキャッシュ。
class VideoMetadataRepository {
  VideoMetadataRepository(this._prefs);

  final SharedPreferences _prefs;
  static const _durationPrefix = 'video_duration_ms_';

  Future<Duration?> getCachedDuration(String videoId) async {
    final ms = _prefs.getInt('$_durationPrefix$videoId');
    if (ms == null || ms <= 0) {
      return null;
    }
    return Duration(milliseconds: ms);
  }

  Future<void> cacheDuration(String videoId, Duration duration) async {
    if (duration.inMilliseconds <= 0) {
      return;
    }
    await _prefs.setInt(
      '$_durationPrefix$videoId',
      duration.inMilliseconds,
    );
  }

  Future<void> clearDuration(String videoId) async {
    await _prefs.remove('$_durationPrefix$videoId');
  }
}
