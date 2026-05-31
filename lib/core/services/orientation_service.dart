import 'package:flutter/services.dart';

/// アプリ側で画面向きを制御する（システムの自動回転に依存しない）。
class OrientationService {
  OrientationService._();

  static const _portrait = [DeviceOrientation.portraitUp];

  static const _landscape = [
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ];

  /// ライブラリ等：縦向き固定。
  static Future<void> lockPortrait() {
    return SystemChrome.setPreferredOrientations(_portrait);
  }

  /// 再生画面：横向き固定。
  static Future<void> lockLandscape() {
    return SystemChrome.setPreferredOrientations(_landscape);
  }
}
