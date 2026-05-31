import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

import '../../core/models/player_launch_args.dart';
import '../../core/models/video_item.dart';
import '../../core/services/orientation_service.dart';
import '../../core/services/pip_service.dart';
import '../settings/player_settings_provider.dart';
import 'controllers/player_hud_controller.dart';
import 'controllers/player_playback_controller.dart';
import 'controllers/player_subtitle_controller.dart';
import 'services/player_audio_service.dart';
import 'services/player_session.dart';
import 'widgets/player_controls_overlay.dart';
import 'widgets/player_gesture_hud.dart';
import 'widgets/player_gesture_layer.dart';
import 'widgets/subtitle_track_sheet.dart';

class PlayerScreen extends ConsumerStatefulWidget {
  const PlayerScreen({required this.args, super.key});

  final PlayerLaunchArgs args;

  @override
  ConsumerState<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends ConsumerState<PlayerScreen> {
  late final Player _player = Player();
  late final VideoController _videoController = VideoController(_player);
  late PlayerPlaybackController _playback;
  late PlayerSubtitleController _subtitles;

  int _queueIndex = 0;
  bool _initialized = false;
  String? _initError;
  bool _locked = false;
  bool _showControls = true;
  bool _pipSupported = false;
  bool _isLandscape = false;

  final _hud = PlayerHudController();

  VideoItem get _current => widget.args.queue[_queueIndex];

  @override
  void initState() {
    super.initState();
    _playback = PlayerPlaybackController(player: _player, ref: ref);
    _subtitles = PlayerSubtitleController(player: _player);
    _queueIndex = widget.args.initialIndex.clamp(0, widget.args.queue.length - 1);
    _playback.playbackRate = ref.read(playerSettingsProvider).defaultPlaybackRate;
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    unawaited(OrientationService.lockPortrait());
    unawaited(_initPipSupport());
    _bindSession();
    unawaited(_loadAndPlay(_current));
  }

  Future<void> _initPipSupport() async {
    final supported = await PipService.isSupported();
    if (mounted) {
      setState(() => _pipSupported = supported);
    }
  }

  void _bindSession() {
    PlayerSession.instance.bind(
      player: _player,
      queue: widget.args.queue,
      index: _queueIndex,
      onNext: _playNext,
      onPrevious: _playPrevious,
    );
    PlayerAudioService.handler.attachPlayer(_player);
  }

  void _syncSessionIndex() {
    PlayerSession.instance.updateIndex(_queueIndex);
    PlayerAudioService.handler.updateNowPlaying(
      _current,
      duration: _playback.duration,
    );
  }

  Future<void> _loadAndPlay(VideoItem video) async {
    setState(() {
      _initialized = false;
      _initError = null;
    });

    try {
      await _subtitles.prepareForVideo(video.filePath);
      _subtitles.listenEmbeddedTracks((_) {
        if (mounted) {
          setState(() {});
        }
      });

      await _playback.loadVideo(
        video,
        currentVideoId: () => _current.id,
        onCompleted: () {
          if (mounted) {
            unawaited(_onVideoCompleted());
          }
        },
      );

      _subtitles.selection = _subtitles.defaultSelection();
      await _subtitles.apply();

      _syncSessionIndex();
      PlayerAudioService.handler.updateNowPlaying(
        _current,
        duration: _playback.duration,
      );

      if (mounted) {
        setState(() {
          _initialized = true;
          _showControls = true;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _initError = e.toString());
      }
    }
  }

  Future<void> _openSubtitlePicker() async {
    final picked = await showSubtitleTrackSheet(
      context: context,
      current: _subtitles.selection,
      hasExternal: _subtitles.subtitlePath != null,
      embeddedTracks: _subtitles.embeddedTracks,
    );
    if (picked == null || !mounted) {
      return;
    }
    setState(() => _subtitles.selection = picked);
    await _subtitles.apply();
  }

  Future<void> _enterPip() async {
    var width = 16;
    var height = 9;
    if (_playback.duration.inMilliseconds > 0) {
      final track = _player.state.tracks.video
          .where((t) => t.w != null && t.h != null && t.w! > 0 && t.h! > 0)
          .firstOrNull;
      if (track != null) {
        width = track.w!;
        height = track.h!;
      }
    }
    await PipService.enter(width: width, height: height);
  }

  Future<void> _onVideoCompleted() async {
    await _playback.saveProgress(_current.id, _playback.position);
    if (_queueIndex < widget.args.queue.length - 1) {
      setState(() => _queueIndex++);
      _syncSessionIndex();
      await _loadAndPlay(_current);
    }
  }

  Future<void> _playNext() async {
    if (_queueIndex >= widget.args.queue.length - 1) {
      return;
    }
    await _playback.saveProgress(_current.id, _playback.position);
    setState(() => _queueIndex++);
    _syncSessionIndex();
    await _loadAndPlay(_current);
  }

  Future<void> _playPrevious() async {
    if (_playback.position.inSeconds > 3) {
      await _playback.seekToStart();
      return;
    }
    if (_queueIndex <= 0) {
      await _playback.seekToStart();
      return;
    }
    await _playback.saveProgress(_current.id, _playback.position);
    setState(() => _queueIndex--);
    _syncSessionIndex();
    await _loadAndPlay(_current);
  }

  Future<void> _setRate(double rate) async {
    await _playback.setRate(rate);
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _toggleOrientation() async {
    final next = !_isLandscape;
    if (next) {
      await OrientationService.lockLandscape();
    } else {
      await OrientationService.lockPortrait();
    }
    if (mounted) {
      setState(() => _isLandscape = next);
    }
  }

  @override
  void dispose() {
    _hud.dispose();
    _playback.dispose();
    _subtitles.dispose();
    unawaited(
      _playback.saveProgress(_current.id, _playback.position),
    );
    unawaited(PlayerAudioService.stopPlayback());
    unawaited(_player.dispose());
    unawaited(OrientationService.lockPortrait());
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  void _toggleControls() {
    if (_locked) {
      return;
    }
    setState(() => _showControls = !_showControls);
  }

  void _refreshHud() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_initError != null) {
      return Scaffold(
        appBar: AppBar(title: Text(_current.title)),
        body: Center(child: Text('再生できませんでした\n$_initError')),
      );
    }

    if (!_initialized) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final queueLength = widget.args.queue.length;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: Video(
              controller: _videoController,
              controls: NoVideoControls,
              fit: BoxFit.contain,
            ),
          ),
          PlayerGestureLayer(
            enabled: !_locked,
            player: _player,
            onTap: _toggleControls,
            onVolumeChanged: (v) => _hud.showVolumeHud(v, _refreshHud),
            onBrightnessChanged: (b) => _hud.showBrightnessHud(b, _refreshHud),
            onSeekChanged: (d, p) => _hud.showSeekHud(d, p, _refreshHud),
            onSeekEnd: () => _hud.hideSeekHud(_refreshHud),
          ),
          if (_hud.seekDelta != null && _hud.seekPreviewPosition != null)
            Positioned.fill(
              child: IgnorePointer(
                child: PlayerSeekHud(
                  delta: _hud.seekDelta!,
                  previewPosition: _hud.seekPreviewPosition!,
                ),
              ),
            ),
          if (_hud.volumeHudPercent != null)
            Positioned.fill(
              child: IgnorePointer(
                child: PlayerGestureHud(
                  icon: volumeHudIcon(_hud.volumeHudPercent!),
                  percent: _hud.volumeHudPercent!,
                ),
              ),
            ),
          if (_hud.brightnessHudPercent != null)
            Positioned.fill(
              child: IgnorePointer(
                child: PlayerGestureHud(
                  icon: brightnessHudIcon(_hud.brightnessHudPercent!),
                  percent: _hud.brightnessHudPercent!,
                ),
              ),
            ),
          if (_showControls && !_locked) ...[
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: PlayerTopControls(
                title: _current.title,
                playbackRate: _playback.playbackRate,
                onRateChanged: _setRate,
                onClose: () => context.pop(),
                hasSubtitleOptions: _subtitles.hasOptions,
                subtitlesActive: _subtitles.isActive,
                onSubtitleTap: _openSubtitlePicker,
                onPipTap: _pipSupported ? _enterPip : null,
                isLandscape: _isLandscape,
                onToggleOrientation: _toggleOrientation,
                onLockToggle: () => setState(() => _locked = !_locked),
                queueIndex: _queueIndex,
                queueLength: queueLength,
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: PlayerBottomControls(
                player: _player,
                showQueueControls: queueLength > 1,
                onPrevious: _playPrevious,
                onNext: _playNext,
              ),
            ),
          ],
          if (_locked)
            Positioned(
              top: MediaQuery.paddingOf(context).top + 8,
              right: 8,
              child: IconButton.filled(
                style: IconButton.styleFrom(
                  backgroundColor: Colors.black54,
                ),
                onPressed: () => setState(() => _locked = false),
                icon: const Icon(Icons.lock, color: Colors.white),
              ),
            ),
        ],
      ),
    );
  }
}
