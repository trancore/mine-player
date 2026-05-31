import 'package:media_kit/media_kit.dart';

import '../../../core/models/video_item.dart';

/// 再生中の [Player] を通知・PiP 等と共有するセッション。
class PlayerSession {
  PlayerSession._();

  static final PlayerSession instance = PlayerSession._();

  Player? player;
  List<VideoItem> queue = const [];
  int index = 0;
  Future<void> Function()? onNext;
  Future<void> Function()? onPrevious;

  bool get hasQueue => queue.length > 1;
  bool get hasNext => index < queue.length - 1;
  bool get hasPrevious => index > 0;

  VideoItem? get currentVideo {
    if (queue.isEmpty || index < 0 || index >= queue.length) {
      return null;
    }
    return queue[index];
  }

  void bind({
    required Player player,
    required List<VideoItem> queue,
    required int index,
    Future<void> Function()? onNext,
    Future<void> Function()? onPrevious,
  }) {
    this.player = player;
    this.queue = queue;
    this.index = index;
    this.onNext = onNext;
    this.onPrevious = onPrevious;
  }

  void updateIndex(int index) {
    this.index = index;
  }

  void clear() {
    player = null;
    queue = const [];
    index = 0;
    onNext = null;
    onPrevious = null;
  }
}
