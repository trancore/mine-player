import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:media_kit/media_kit.dart';

import '../../../core/models/video_item.dart';
import 'player_session.dart';

/// バックグラウンド再生用の通知コントロール。
class PlayerAudioHandler extends BaseAudioHandler with SeekHandler {
  final List<StreamSubscription<dynamic>> _subscriptions = [];

  void attachPlayer(Player player) {
    for (final sub in _subscriptions) {
      unawaited(sub.cancel());
    }
    _subscriptions.clear();

    void sync() => _syncPlaybackState(player);

    _subscriptions.addAll([
      player.stream.playing.listen((_) => sync()),
      player.stream.position.listen((_) => sync()),
      player.stream.duration.listen((_) => sync()),
      player.stream.buffering.listen((_) => sync()),
      player.stream.completed.listen((_) => sync()),
    ]);
    sync();
  }

  void detachPlayer() {
    for (final sub in _subscriptions) {
      unawaited(sub.cancel());
    }
    _subscriptions.clear();
  }

  void updateNowPlaying(VideoItem video, {Duration? duration}) {
    mediaItem.add(
      MediaItem(
        id: video.id,
        title: video.title,
        duration: duration ?? video.duration,
        artUri: null,
      ),
    );
    _syncPlaybackState(PlayerSession.instance.player);
  }

  void _syncPlaybackState(Player? player) {
    if (player == null) {
      return;
    }

    final session = PlayerSession.instance;
    final processing = player.state.buffering
        ? AudioProcessingState.loading
        : player.state.completed
            ? AudioProcessingState.completed
            : AudioProcessingState.ready;

    final controls = <MediaControl>[
      if (session.hasPrevious) MediaControl.skipToPrevious,
      if (player.state.playing) MediaControl.pause else MediaControl.play,
      if (session.hasNext) MediaControl.skipToNext,
    ];

    final compactIndices = <int>[
      if (session.hasPrevious) 0,
      if (session.hasPrevious) 1 else 0,
      if (session.hasNext)
        (session.hasPrevious ? 2 : 1)
      else if (session.hasPrevious)
        1,
    ];

    playbackState.add(
      playbackState.value.copyWith(
        controls: controls,
        systemActions: const {
          MediaAction.seek,
          MediaAction.seekForward,
          MediaAction.seekBackward,
        },
        androidCompactActionIndices: compactIndices,
        processingState: processing,
        playing: player.state.playing,
        updatePosition: player.state.position,
        bufferedPosition: player.state.buffer,
        speed: player.state.rate,
        queueIndex: session.index,
      ),
    );
  }

  @override
  Future<void> play() async {
    final player = PlayerSession.instance.player;
    if (player == null) {
      return;
    }
    await player.play();
  }

  @override
  Future<void> pause() async {
    final player = PlayerSession.instance.player;
    if (player == null) {
      return;
    }
    await player.pause();
  }

  @override
  Future<void> seek(Duration position) async {
    final player = PlayerSession.instance.player;
    if (player == null) {
      return;
    }
    await player.seek(position);
  }

  @override
  Future<void> skipToNext() async {
    final onNext = PlayerSession.instance.onNext;
    if (onNext == null) {
      return;
    }
    await onNext();
  }

  @override
  Future<void> skipToPrevious() async {
    final onPrevious = PlayerSession.instance.onPrevious;
    if (onPrevious == null) {
      return;
    }
    await onPrevious();
  }

  /// 通知を解除し、セッション切断後はコントロールを無効にする。
  @override
  Future<void> stop() async {
    detachPlayer();
    await PlayerSession.instance.player?.pause();
    PlayerSession.instance.clear();
    await super.stop();
  }
}
