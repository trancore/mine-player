import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/playlist.dart';
import '../../core/navigation/player_navigation.dart';
import '../../core/utils/path_utils.dart';
import '../library/widgets/video_action_sheet.dart';
import '../library/widgets/video_list_tile.dart';
import 'providers/playlist_provider.dart';

class PlaylistDetailScreen extends ConsumerWidget {
  const PlaylistDetailScreen({required this.playlistId, super.key});

  final String playlistId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final queue = ref.watch(playlistQueueProvider(playlistId));
    final userPlaylists = ref.watch(userPlaylistsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(_titleFor(playlistId, userPlaylists)),
        actions: [
          queue.when(
            data: (items) => items.isEmpty
                ? const SizedBox.shrink()
                : IconButton(
                    tooltip: '連続再生',
                    icon: const Icon(Icons.play_arrow),
                    onPressed: () => openPlayer(context, queue: items),
                  ),
            loading: () => const SizedBox.shrink(),
            error: (_, _) => const SizedBox.shrink(),
          ),
        ],
      ),
      body: queue.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => const Center(child: Text('読み込みに失敗しました')),
        data: (items) {
          if (items.isEmpty) {
            return const Center(child: Text('動画がありません'));
          }
          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final video = items[index];
              return VideoListTile(
                video: video,
                onTap: () => openPlayer(
                  context,
                  queue: items,
                  initialIndex: index,
                ),
                onAddToPlaylist: () => showVideoActionSheet(
                  context,
                  ref,
                  video,
                  queue: items,
                ),
              );
            },
          );
        },
      ),
    );
  }

  String _titleFor(String id, AsyncValue<List<Playlist>> userPlaylists) {
    if (id == 'recent') {
      return '最近見た';
    }
    if (id.startsWith('folder:')) {
      return folderNameFromPath(id.replaceFirst('folder:', ''));
    }
    return userPlaylists.maybeWhen(
      data: (playlists) {
        final match = playlists.where((p) => p.id == id).firstOrNull;
        return match?.name ?? 'プレイリスト';
      },
      orElse: () => 'プレイリスト',
    );
  }
}
