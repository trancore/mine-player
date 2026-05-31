import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/playlist_provider.dart';

class AddToPlaylistSheet extends ConsumerWidget {
  const AddToPlaylistSheet({required this.videoId, super.key});

  final String videoId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playlists = ref.watch(userPlaylistsProvider);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('プレイリストに追加', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            playlists.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => const Text('読み込みに失敗しました'),
              data: (items) {
                if (items.isEmpty) {
                  return const Text('プレイリストがありません。プレイリストタブで作成してください。');
                }
                return Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final playlist = items[index];
                      return ListTile(
                        title: Text(playlist.name),
                        onTap: () async {
                          await ref
                              .read(playlistActionsProvider)
                              .addVideoToUserPlaylist(playlist.id, videoId);
                          if (context.mounted) {
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('「${playlist.name}」に追加しました'),
                              ),
                            );
                          }
                        },
                      );
                    },
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
