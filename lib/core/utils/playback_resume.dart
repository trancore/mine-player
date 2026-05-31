import '../../core/constants/playback_thresholds.dart';

/// 保存済み再生位置から seek 先を決定する。
///
/// seek 不要（先頭から再生）の場合は null を返す。
Duration? resumeSeekTarget({
  required Duration? savedPosition,
  required Duration totalDuration,
}) {
  if (!PlaybackThresholds.hasResumeProgress(savedPosition)) {
    return null;
  }

  final position = savedPosition!;

  if (totalDuration.inMilliseconds <= 0) {
    return position;
  }

  if (position >=
      totalDuration - const Duration(seconds: PlaybackThresholds.endBufferSeconds)) {
    return null;
  }

  return position;
}
