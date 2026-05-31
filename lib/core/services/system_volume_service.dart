import 'dart:io';

import 'package:flutter/services.dart';

/// Android のシステム音量（STREAM_MUSIC）を操作する。
class SystemVolumeService {
  SystemVolumeService._();

  static const _channel = MethodChannel('com.trancore.mineplayer/volume');

  /// 現在の音量（0.0〜1.0）。
  static Future<double> getVolume() async {
    if (!Platform.isAndroid) {
      return 1.0;
    }
    try {
      final volume = await _channel.invokeMethod<double>('getVolume');
      return volume?.clamp(0.0, 1.0) ?? 1.0;
    } on PlatformException {
      return 1.0;
    }
  }

  /// 音量を設定（0.0〜1.0）。
  static Future<void> setVolume(double volume) async {
    if (!Platform.isAndroid) {
      return;
    }
    try {
      await _channel.invokeMethod<void>(
        'setVolume',
        <String, double>{'volume': volume.clamp(0.0, 1.0)},
      );
    } on PlatformException {
      // 無視（エミュレータ等）
    }
  }

  static int toPercent(double volume) => (volume.clamp(0.0, 1.0) * 100).round();
}
