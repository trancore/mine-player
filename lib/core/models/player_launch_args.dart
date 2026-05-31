import 'video_item.dart';

/// プレイヤー起動時のキュー情報。
class PlayerLaunchArgs {
  const PlayerLaunchArgs({
    required this.queue,
    this.initialIndex = 0,
  });

  final List<VideoItem> queue;
  final int initialIndex;

  VideoItem get initialVideo => queue[initialIndex];
}
