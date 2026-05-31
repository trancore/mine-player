import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/video_item.dart';
import '../../../core/providers/video_list_provider.dart';
import '../../../core/repositories/playback_progress_repository.dart';
import '../../../core/services/video_delete_service.dart';
import '../../playlist/providers/playlist_provider.dart';
import 'filtered_video_list_provider.dart';

final videoActionsProvider = Provider<VideoActions>((ref) {
  return VideoActions(ref);
});

class VideoActions {
  VideoActions(this._ref);

  final Ref _ref;

  Future<bool> deleteVideo(VideoItem video) async {
    final ok = await _ref.read(videoDeleteServiceProvider).delete(video);
    if (!ok) {
      return false;
    }
    _ref.invalidate(savedPositionProvider(video.id));
    _ref.invalidate(userPlaylistsProvider);
    _ref.invalidate(recentPlaylistProvider);
    await _ref.read(videoListProvider.notifier).refresh();
    return true;
  }

  Future<void> playFromBeginning(VideoItem video) async {
    await _ref.read(playbackProgressRepositoryProvider).clearPosition(video.id);
    _ref.invalidate(savedPositionProvider(video.id));
  }
}
