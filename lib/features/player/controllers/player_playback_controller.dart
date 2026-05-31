import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:media_kit/media_kit.dart';

import '../../../core/models/video_item.dart';
import '../../../core/repositories/playback_progress_repository.dart';
import '../../../core/repositories/video_metadata_repository.dart';
import '../../../core/repositories/watch_history_repository.dart';
import '../../../core/utils/playback_resume.dart';

/// メディアの読み込み・再生位置保存・duration 解決を担当する。
class PlayerPlaybackController {
  PlayerPlaybackController({
    required this.player,
    required this.ref,
  });

  final Player player;
  final WidgetRef ref;

  double playbackRate = 1.0;

  Timer? _progressTimer;
  StreamSubscription<bool>? _completedSub;

  Duration get position => player.state.position;
  Duration get duration => player.state.duration;

  Future<void> loadVideo(
    VideoItem video, {
    required VoidCallback onCompleted,
    required String Function() currentVideoId,
  }) async {
    final saved = await ref
        .read(playbackProgressRepositoryProvider)
        .getPosition(video.id);

    await player.open(Media(video.filePath));
    await player.setVolume(100);
    await player.setRate(playbackRate);

    final resolved = await resolveDuration(video);
    final seekTarget = resumeSeekTarget(
      savedPosition: saved,
      totalDuration: resolved,
    );
    if (seekTarget != null) {
      await player.seek(seekTarget);
    }

    if (resolved.inMilliseconds > 0) {
      await ref
          .read(videoMetadataRepositoryProvider)
          .cacheDuration(video.id, resolved);
    }

    _startProgressTimer(currentVideoId);
    await _bindCompletedHandler(onCompleted);
  }

  Future<Duration> resolveDuration(VideoItem video) async {
    var resolved = player.state.duration;
    if (resolved.inMilliseconds > 0) {
      return resolved;
    }

    try {
      resolved = await player.stream.duration
          .firstWhere((d) => d.inMilliseconds > 0)
          .timeout(const Duration(seconds: 3));
      if (resolved.inMilliseconds > 0) {
        return resolved;
      }
    } catch (_) {}

    final cached = await ref
        .read(videoMetadataRepositoryProvider)
        .getCachedDuration(video.id);
    if (cached != null && cached.inMilliseconds > 0) {
      return cached;
    }

    if (video.duration.inMilliseconds > 0) {
      return video.duration;
    }

    return Duration.zero;
  }

  Future<void> saveProgress(String videoId, Duration position) async {
    if (position.inMilliseconds <= 0) {
      return;
    }
    await ref
        .read(playbackProgressRepositoryProvider)
        .savePosition(videoId, position);
    await ref.read(watchHistoryRepositoryProvider).recordWatch(videoId, position);
  }

  Future<void> setRate(double rate) async {
    playbackRate = rate;
    await player.setRate(rate);
  }

  Future<void> seekToStart() => player.seek(Duration.zero);

  void dispose() {
    _progressTimer?.cancel();
    unawaited(_completedSub?.cancel());
  }

  void _startProgressTimer(String Function() currentVideoId) {
    _progressTimer?.cancel();
    _progressTimer = Timer.periodic(
      const Duration(seconds: 5),
      (_) => unawaited(
        saveProgress(currentVideoId(), player.state.position),
      ),
    );
  }

  Future<void> _bindCompletedHandler(VoidCallback onCompleted) async {
    await _completedSub?.cancel();
    _completedSub = player.stream.completed.listen((completed) {
      if (completed) {
        onCompleted();
      }
    });
  }
}
