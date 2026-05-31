import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/playlist.dart';
import '../../../core/models/video_item.dart';
import '../../../core/providers/video_list_provider.dart';
import '../../../core/repositories/playlist_repository.dart';
import '../../../core/repositories/watch_history_repository.dart';
import '../../../core/utils/path_utils.dart';

final userPlaylistsProvider = FutureProvider<List<Playlist>>((ref) async {
  return ref.read(playlistRepositoryProvider).getUserPlaylists();
});

final folderPlaylistsProvider = FutureProvider<List<Playlist>>((ref) async {
  final videos = await ref.watch(videoListProvider.future);
  final folders = <String, List<String>>{};
  for (final video in videos) {
    folders.putIfAbsent(video.folderPath, () => []).add(video.id);
  }
  return folders.entries.map((e) {
    final name = folderNameFromPath(e.key);
    return Playlist(
      id: 'folder:${e.key}',
      name: name,
      type: PlaylistType.folder,
      folderPath: e.key,
      videoIds: e.value,
    );
  }).toList()
    ..sort((a, b) => a.name.compareTo(b.name));
});

final recentPlaylistProvider = FutureProvider<Playlist?>((ref) async {
  final recentIds =
      await ref.read(watchHistoryRepositoryProvider).getRecentVideoIds();
  if (recentIds.isEmpty) {
    return null;
  }
  return Playlist(
    id: 'recent',
    name: '最近見た',
    type: PlaylistType.recent,
    videoIds: recentIds,
  );
});

/// プレイリスト ID から再生キューを解決する。
final playlistQueueProvider =
    FutureProvider.family<List<VideoItem>, String>((ref, playlistId) async {
  final allVideos = await ref.watch(videoListProvider.future);
  final byId = {for (final v in allVideos) v.id: v};

  Playlist? playlist;
  if (playlistId == 'recent') {
    playlist = await ref.watch(recentPlaylistProvider.future);
  } else if (playlistId.startsWith('folder:')) {
    final folders = await ref.watch(folderPlaylistsProvider.future);
    playlist = folders.where((p) => p.id == playlistId).firstOrNull;
  } else {
    final user = await ref.watch(userPlaylistsProvider.future);
    playlist = user.where((p) => p.id == playlistId).firstOrNull;
  }

  if (playlist == null) {
    return [];
  }

  return playlist.videoIds
      .map((id) => byId[id])
      .whereType<VideoItem>()
      .toList();
});

final playlistActionsProvider = Provider<PlaylistActions>((ref) {
  return PlaylistActions(ref);
});

class PlaylistActions {
  PlaylistActions(this._ref);
  final Ref _ref;

  Future<Playlist> create(String name) async {
    final playlist =
        await _ref.read(playlistRepositoryProvider).createPlaylist(name);
    _ref.invalidate(userPlaylistsProvider);
    return playlist;
  }

  Future<void> delete(String id) async {
    await _ref.read(playlistRepositoryProvider).deletePlaylist(id);
    _ref.invalidate(userPlaylistsProvider);
  }

  Future<void> addVideoToUserPlaylist(String playlistId, String videoId) async {
    await _ref.read(playlistRepositoryProvider).addVideo(playlistId, videoId);
    _ref.invalidate(userPlaylistsProvider);
  }
}
