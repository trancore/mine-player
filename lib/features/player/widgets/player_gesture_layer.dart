import 'dart:async';

import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart';

import '../../../core/services/brightness_service.dart';
import '../../../core/services/system_volume_service.dart';

enum _GestureMode { undecided, seek, volume, brightness }

/// タップ・左右シーク・左輝度・右音量を方向で振り分ける。
class PlayerGestureLayer extends StatefulWidget {
  const PlayerGestureLayer({
    required this.enabled,
    required this.player,
    required this.onTap,
    required this.onVolumeChanged,
    required this.onBrightnessChanged,
    required this.onSeekChanged,
    required this.onSeekEnd,
    super.key,
  });

  final bool enabled;
  final Player player;
  final VoidCallback onTap;
  final ValueChanged<int> onVolumeChanged;
  final ValueChanged<int> onBrightnessChanged;
  final void Function(Duration delta, Duration previewPosition) onSeekChanged;
  final VoidCallback onSeekEnd;

  static const _slop = 12.0;
  static const _brightnessEdgeFraction = 0.3;
  static const _seekRangeMs = 120000;

  @override
  State<PlayerGestureLayer> createState() => _PlayerGestureLayerState();
}

class _PlayerGestureLayerState extends State<PlayerGestureLayer> {
  _GestureMode _mode = _GestureMode.undecided;
  double? _startX;
  double? _startY;
  Duration _dragStartPosition = Duration.zero;
  double _startVolume = 0.5;
  double _startBrightness = 0.5;

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) {
      return const SizedBox.shrink();
    }

    return Positioned.fill(
      child: Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: _onPointerDown,
        onPointerMove: _onPointerMove,
        onPointerUp: _onPointerUp,
        onPointerCancel: _onPointerUp,
        child: const SizedBox.expand(),
      ),
    );
  }

  Future<void> _onPointerDown(PointerDownEvent event) async {
    _mode = _GestureMode.undecided;
    _startX = event.position.dx;
    _startY = event.position.dy;
    _dragStartPosition = widget.player.state.position;
    _startVolume = await SystemVolumeService.getVolume();
    try {
      _startBrightness = await BrightnessService.getBrightness();
    } catch (_) {
      _startBrightness = 0.5;
    }
  }

  void _onPointerMove(PointerMoveEvent event) {
    final startX = _startX;
    final startY = _startY;
    if (startX == null || startY == null) {
      return;
    }

    final dx = event.position.dx - startX;
    final dy = event.position.dy - startY;

    if (_mode == _GestureMode.undecided) {
      if (dx.abs() < PlayerGestureLayer._slop &&
          dy.abs() < PlayerGestureLayer._slop) {
        return;
      }
      if (dx.abs() > dy.abs()) {
        _mode = _GestureMode.seek;
      } else if (startX < MediaQuery.sizeOf(context).width *
          PlayerGestureLayer._brightnessEdgeFraction) {
        _mode = _GestureMode.brightness;
      } else {
        _mode = _GestureMode.volume;
      }
    }

    switch (_mode) {
      case _GestureMode.seek:
        unawaited(_updateSeek(dx));
      case _GestureMode.volume:
        unawaited(_updateVolume(startY, event.position.dy));
      case _GestureMode.brightness:
        unawaited(_updateBrightness(startY, event.position.dy));
      case _GestureMode.undecided:
        break;
    }
  }

  Future<void> _updateSeek(double dx) async {
    final width = MediaQuery.sizeOf(context).width;
    final seekMs = (dx / width * PlayerGestureLayer._seekRangeMs).round();
    final target = _clampPosition(
      _dragStartPosition + Duration(milliseconds: seekMs),
    );
    final delta = target - _dragStartPosition;
    widget.onSeekChanged(delta, target);
    await widget.player.seek(target);
  }

  Duration _clampPosition(Duration target) {
    if (target < Duration.zero) {
      return Duration.zero;
    }
    final duration = widget.player.state.duration;
    if (duration.inMilliseconds > 0 && target > duration) {
      return duration;
    }
    return target;
  }

  Future<void> _updateVolume(double startY, double currentY) async {
    final height = MediaQuery.sizeOf(context).height;
    final delta = startY - currentY;
    final next = (_startVolume + delta / height).clamp(0.0, 1.0);
    await SystemVolumeService.setVolume(next);
    widget.onVolumeChanged(SystemVolumeService.toPercent(next));
  }

  Future<void> _updateBrightness(double startY, double currentY) async {
    final height = MediaQuery.sizeOf(context).height;
    final delta = startY - currentY;
    final next = (_startBrightness + delta / height).clamp(0.05, 1.0);
    try {
      await BrightnessService.setBrightness(next);
      widget.onBrightnessChanged((next * 100).round());
    } catch (_) {}
  }

  void _onPointerUp(PointerEvent event) {
    final startX = _startX;
    final startY = _startY;
    if (_mode == _GestureMode.undecided && startX != null && startY != null) {
      final dx = (event.position.dx - startX).abs();
      final dy = (event.position.dy - startY).abs();
      if (dx < PlayerGestureLayer._slop && dy < PlayerGestureLayer._slop) {
        widget.onTap();
      }
    }
    if (_mode == _GestureMode.seek) {
      widget.onSeekEnd();
    }
    _mode = _GestureMode.undecided;
    _startX = null;
    _startY = null;
  }
}
