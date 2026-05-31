import 'dart:io';

import 'package:flutter/services.dart';

/// Android 8+ のピクチャ・イン・ピクチャ。
class PipService {
  static const _channel = MethodChannel('com.trancore.mineplayer/pip');

  static Future<bool> isSupported() async {
    if (!Platform.isAndroid) {
      return false;
    }
    try {
      final supported = await _channel.invokeMethod<bool>('isSupported');
      return supported ?? false;
    } on PlatformException {
      return false;
    }
  }

  /// [width]/[height] は動画のアスペクト比（0 なら 16:9）。
  static Future<bool> enter({int width = 16, int height = 9}) async {
    if (!Platform.isAndroid) {
      return false;
    }
    try {
      final entered = await _channel.invokeMethod<bool>(
        'enter',
        <String, int>{'width': width, 'height': height},
      );
      return entered ?? false;
    } on PlatformException {
      return false;
    }
  }
}
