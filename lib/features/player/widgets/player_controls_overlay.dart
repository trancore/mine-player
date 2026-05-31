import 'dart:async';

import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart';

import '../../../core/constants/playback_rates.dart';
import '../../../core/utils/duration_format.dart';

/// 再生画面の上部コントロール。
class PlayerTopControls extends StatelessWidget {
  const PlayerTopControls({
    required this.title,
    required this.playbackRate,
    required this.onRateChanged,
    required this.onClose,
    required this.hasSubtitleOptions,
    required this.subtitlesActive,
    required this.onSubtitleTap,
    required this.onPipTap,
    required this.isLandscape,
    required this.onToggleOrientation,
    required this.onLockToggle,
    required this.queueIndex,
    required this.queueLength,
    super.key,
  });

  final String title;
  final double playbackRate;
  final ValueChanged<double> onRateChanged;
  final VoidCallback onClose;
  final bool hasSubtitleOptions;
  final bool subtitlesActive;
  final VoidCallback onSubtitleTap;
  final Future<void> Function()? onPipTap;
  final bool isLandscape;
  final Future<void> Function() onToggleOrientation;
  final VoidCallback onLockToggle;
  final int queueIndex;
  final int queueLength;

  @override
  Widget build(BuildContext context) {
    return _PlayerGradientBar(
      top: true,
      child: SafeArea(
        bottom: false,
        child: _PlayerTopBar(
          title: title,
          playbackRate: playbackRate,
          onRateChanged: onRateChanged,
          onClose: onClose,
          hasSubtitleOptions: hasSubtitleOptions,
          subtitlesActive: subtitlesActive,
          onSubtitleTap: onSubtitleTap,
          onPipTap: onPipTap,
          isLandscape: isLandscape,
          onToggleOrientation: onToggleOrientation,
          onLockToggle: onLockToggle,
          queueIndex: queueIndex,
          queueLength: queueLength,
        ),
      ),
    );
  }
}

/// 再生画面の下部コントロール。
class PlayerBottomControls extends StatelessWidget {
  const PlayerBottomControls({
    required this.player,
    required this.showQueueControls,
    required this.onPrevious,
    required this.onNext,
    super.key,
  });

  final Player player;
  final bool showQueueControls;
  final Future<void> Function() onPrevious;
  final Future<void> Function() onNext;

  @override
  Widget build(BuildContext context) {
    return _PlayerGradientBar(
      child: SafeArea(
        top: false,
        child: _PlayerBottomBar(
          player: player,
          showQueueControls: showQueueControls,
          onPrevious: onPrevious,
          onNext: onNext,
        ),
      ),
    );
  }
}

class _PlayerGradientBar extends StatelessWidget {
  const _PlayerGradientBar({
    required this.child,
    this.top = false,
  });

  final Widget child;
  final bool top;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: top ? Alignment.topCenter : Alignment.bottomCenter,
          end: top ? Alignment.bottomCenter : Alignment.topCenter,
          colors: const [Color(0xE6000000), Color(0x66000000), Color(0x00000000)],
        ),
      ),
      child: child,
    );
  }
}

class _PlayerTopBar extends StatelessWidget {
  const _PlayerTopBar({
    required this.title,
    required this.playbackRate,
    required this.onRateChanged,
    required this.onClose,
    required this.hasSubtitleOptions,
    required this.subtitlesActive,
    required this.onSubtitleTap,
    required this.onPipTap,
    required this.isLandscape,
    required this.onToggleOrientation,
    required this.onLockToggle,
    required this.queueIndex,
    required this.queueLength,
  });

  final String title;
  final double playbackRate;
  final ValueChanged<double> onRateChanged;
  final VoidCallback onClose;
  final bool hasSubtitleOptions;
  final bool subtitlesActive;
  final VoidCallback onSubtitleTap;
  final Future<void> Function()? onPipTap;
  final bool isLandscape;
  final Future<void> Function() onToggleOrientation;
  final VoidCallback onLockToggle;
  final int queueIndex;
  final int queueLength;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      child: Row(
        children: [
          IconButton(
            onPressed: onClose,
            icon: const Icon(Icons.arrow_back, color: Colors.white),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (queueLength > 1)
                  Text(
                    '${queueIndex + 1} / $queueLength',
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
              ],
            ),
          ),
          IconButton(
            tooltip: isLandscape ? '縦向き' : '横向き',
            onPressed: () => unawaited(onToggleOrientation()),
            icon: Icon(
              isLandscape
                  ? Icons.stay_current_portrait
                  : Icons.stay_current_landscape,
              color: Colors.white,
            ),
          ),
          PopupMenuButton<double>(
            tooltip: '再生速度',
            onSelected: onRateChanged,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                '${playbackRate}x',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            itemBuilder: (context) => [
              for (final rate in kPlaybackRates)
                CheckedPopupMenuItem<double>(
                  value: rate,
                  checked: rate == playbackRate,
                  child: Text('${rate}x'),
                ),
            ],
          ),
          PopupMenuButton<void>(
            icon: const Icon(Icons.more_vert, color: Colors.white),
            tooltip: 'その他',
            itemBuilder: (context) => [
              if (hasSubtitleOptions)
                PopupMenuItem(
                  onTap: onSubtitleTap,
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      subtitlesActive ? Icons.subtitles : Icons.subtitles_off,
                    ),
                    title: const Text('字幕'),
                    dense: true,
                  ),
                ),
              if (onPipTap != null)
                PopupMenuItem(
                  onTap: () => unawaited(onPipTap!()),
                  child: const ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.picture_in_picture_alt),
                    title: Text('PiP'),
                    dense: true,
                  ),
                ),
              PopupMenuItem(
                onTap: onLockToggle,
                child: const ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.lock_open),
                  title: Text('画面ロック'),
                  dense: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PlayerBottomBar extends StatelessWidget {
  const _PlayerBottomBar({
    required this.player,
    required this.showQueueControls,
    required this.onPrevious,
    required this.onNext,
  });

  final Player player;
  final bool showQueueControls;
  final Future<void> Function() onPrevious;
  final Future<void> Function() onNext;

  @override
  Widget build(BuildContext context) {
    final sliderTheme = SliderTheme.of(context).copyWith(
      activeTrackColor: Colors.white,
      inactiveTrackColor: Colors.white38,
      thumbColor: Colors.white,
      overlayColor: Colors.white24,
      trackHeight: 3,
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
      child: StreamBuilder<Duration>(
        stream: player.stream.position,
        initialData: player.state.position,
        builder: (context, posSnap) {
          final position = posSnap.data ?? Duration.zero;
          return StreamBuilder<Duration>(
            stream: player.stream.duration,
            initialData: player.state.duration,
            builder: (context, durSnap) {
              final total = durSnap.data ?? Duration.zero;
              final maxMs = total.inMilliseconds.clamp(1, 1 << 31);
              final posMs = position.inMilliseconds.clamp(0, maxMs);

              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SliderTheme(
                    data: sliderTheme,
                    child: Slider(
                      value: posMs.toDouble(),
                      max: maxMs.toDouble(),
                      onChanged: (v) =>
                          player.seek(Duration(milliseconds: v.round())),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Row(
                      children: [
                        Text(
                          formatDuration(position),
                          style: const TextStyle(color: Colors.white, fontSize: 13),
                        ),
                        const Spacer(),
                        Text(
                          formatDuration(total),
                          style: const TextStyle(color: Colors.white70, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  StreamBuilder<bool>(
                    stream: player.stream.playing,
                    initialData: player.state.playing,
                    builder: (context, playingSnap) {
                      final playing = playingSnap.data ?? player.state.playing;
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 56,
                            child: showQueueControls
                                ? IconButton(
                                    iconSize: 40,
                                    onPressed: () => unawaited(onPrevious()),
                                    icon: const Icon(
                                      Icons.skip_previous,
                                      color: Colors.white,
                                    ),
                                  )
                                : null,
                          ),
                          IconButton(
                            iconSize: 64,
                            padding: EdgeInsets.zero,
                            onPressed: () =>
                                playing ? player.pause() : player.play(),
                            icon: Icon(
                              playing
                                  ? Icons.pause_circle_filled
                                  : Icons.play_circle_filled,
                              color: Colors.white,
                              size: 64,
                            ),
                          ),
                          SizedBox(
                            width: 56,
                            child: showQueueControls
                                ? IconButton(
                                    iconSize: 40,
                                    onPressed: () => unawaited(onNext()),
                                    icon: const Icon(
                                      Icons.skip_next,
                                      color: Colors.white,
                                    ),
                                  )
                                : null,
                          ),
                        ],
                      );
                    },
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
