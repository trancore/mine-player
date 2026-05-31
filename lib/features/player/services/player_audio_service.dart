import 'package:audio_service/audio_service.dart';

import 'player_audio_handler.dart';

/// [AudioService] の初期化とハンドラ参照。
class PlayerAudioService {
  PlayerAudioService._();

  static PlayerAudioHandler? _handler;

  static PlayerAudioHandler get handler {
    final h = _handler;
    if (h == null) {
      throw StateError('PlayerAudioService is not initialized');
    }
    return h;
  }

  static Future<void> init() async {
    if (_handler != null) {
      return;
    }
    _handler = await AudioService.init(
      builder: PlayerAudioHandler.new,
      config: AudioServiceConfig(
        androidNotificationChannelId: 'com.trancore.mineplayer.playback',
        androidNotificationChannelName: '再生',
        // ongoing と stopForegroundOnPause:false は併用不可（audio_service の assertion）
        androidNotificationOngoing: false,
        androidStopForegroundOnPause: false,
      ),
    );
  }

  /// 再生通知を閉じ、コントロールを無効化する。
  static Future<void> stopPlayback() async {
    final h = _handler;
    if (h == null) {
      return;
    }
    await h.stop();
  }
}
