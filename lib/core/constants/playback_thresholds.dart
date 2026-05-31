/// 再生位置・視聴状態の判定しきい値。
abstract final class PlaybackThresholds {
  static const minResumeSeconds = 5;
  static const watchedRatio = 0.9;
  static const endBufferSeconds = 10;
  static final epoch = DateTime.fromMillisecondsSinceEpoch(0);

  static bool hasResumeProgress(Duration? position) =>
      position != null && position.inSeconds >= minResumeSeconds;

  static bool isWatched(Duration position, Duration totalDuration) {
    if (totalDuration.inMilliseconds <= 0) {
      return false;
    }
    return position.inMilliseconds >=
        totalDuration.inMilliseconds * watchedRatio;
  }

  static bool isInProgress(Duration position, Duration totalDuration) {
    if (position.inSeconds < minResumeSeconds) {
      return false;
    }
    if (totalDuration.inMilliseconds <= 0) {
      return true;
    }
    final ratio = position.inMilliseconds / totalDuration.inMilliseconds;
    return ratio < watchedRatio;
  }
}
