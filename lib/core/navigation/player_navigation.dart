import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/player_launch_args.dart';
import '../models/video_item.dart';
import '../../router/app_router.dart';

/// プレイヤー画面へ遷移する。
void openPlayer(
  BuildContext context, {
  required List<VideoItem> queue,
  VideoItem? video,
  int? initialIndex,
}) {
  final index = initialIndex ??
      (video != null ? queue.indexWhere((v) => v.id == video.id) : 0);
  context.push(
    AppRoutes.player,
    extra: PlayerLaunchArgs(
      queue: queue,
      initialIndex: index >= 0 ? index : 0,
    ),
  );
}
