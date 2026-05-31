import 'dart:async';

import 'package:flutter/foundation.dart';

/// プレイヤー画面のジェスチャー HUD（音量・輝度・シーク）表示を管理する。
class PlayerHudController {
  int? volumeHudPercent;
  int? brightnessHudPercent;
  Duration? seekDelta;
  Duration? seekPreviewPosition;

  Timer? _volumeHudTimer;
  Timer? _brightnessHudTimer;
  Timer? _seekHudTimer;

  void dispose() {
    _volumeHudTimer?.cancel();
    _brightnessHudTimer?.cancel();
    _seekHudTimer?.cancel();
  }

  void showSeekHud(
    Duration delta,
    Duration previewPosition,
    VoidCallback onChanged,
  ) {
    _seekHudTimer?.cancel();
    seekDelta = delta;
    seekPreviewPosition = previewPosition;
    volumeHudPercent = null;
    brightnessHudPercent = null;
    onChanged();
  }

  void hideSeekHud(VoidCallback onChanged) {
    _seekHudTimer?.cancel();
    _seekHudTimer = Timer(const Duration(milliseconds: 800), () {
      seekDelta = null;
      seekPreviewPosition = null;
      onChanged();
    });
  }

  void showVolumeHud(int volumePercent, VoidCallback onChanged) {
    _volumeHudTimer?.cancel();
    volumeHudPercent = volumePercent;
    brightnessHudPercent = null;
    onChanged();
    _volumeHudTimer = Timer(const Duration(milliseconds: 1200), () {
      volumeHudPercent = null;
      onChanged();
    });
  }

  void showBrightnessHud(int brightnessPercent, VoidCallback onChanged) {
    _brightnessHudTimer?.cancel();
    brightnessHudPercent = brightnessPercent;
    volumeHudPercent = null;
    onChanged();
    _brightnessHudTimer = Timer(const Duration(milliseconds: 1200), () {
      brightnessHudPercent = null;
      onChanged();
    });
  }
}
