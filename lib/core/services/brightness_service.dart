import 'package:flutter/services.dart';

/// 画面輝度（Android WindowManager）。screen_brightness プラグインの代替。
class BrightnessService {
  BrightnessService._();

  static const _channel = MethodChannel('com.trancore.mineplayer/brightness');

  static Future<double> getBrightness() async {
    final value = await _channel.invokeMethod<double>('getBrightness');
    return value ?? 0.5;
  }

  static Future<void> setBrightness(double brightness) async {
    await _channel.invokeMethod<void>(
      'setBrightness',
      {'brightness': brightness.clamp(0.05, 1.0)},
    );
  }
}
