import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../router/app_router.dart';
import 'providers/playlist_provider.dart';

class PlaylistsScreen extends ConsumerWidget {
  const PlaylistsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recent = ref.watch(recentPlaylistProvider);
    final folders = ref.watch(folderPlaylistsProvider);
    final user = ref.watch(userPlaylistsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('プレイリスト'),
        actions: [
          IconButton(
            tooltip: 'プレイリストを作成',
            icon: const Icon(Icons.add),
            onPressed: () => _createPlaylist(context, ref),
          ),
        ],
      ),
      body: ListView(
        children: [
          _SectionHeader(title: '自動'),
          recent.when(
            loading: () => const _LoadingTile(),
            error: (_, _) => const ListTile(title: Text('最近見たの読み込みに失敗')),
            data: (playlist) {
              if (playlist == null) {
                return const ListTile(
                  title: Text('最近見た'),
                  subtitle: Text('まだ視聴履歴がありません'),
                );
              }
              return ListTile(
                leading: const Icon(Icons.history),
                title: Text(playlist.name),
                subtitle: Text('${playlist.videoIds.length} 本'),
                onTap: () => context.push(
                  AppRoutes.playlistDetail,
                  extra: playlist.id,
                ),
              );
            },
          ),
          folders.when(
            loading: () => const _LoadingTile(),
            error: (_, _) => const ListTile(title: Text('フォルダの読み込みに失敗')),
            data: (items) {
              if (items.isEmpty) {
                return const ListTile(
                  title: Text('フォルダ単位'),
                  subtitle: Text('フォルダがありません'),
                );
              }
              return Column(
                children: items
                    .map(
                      (p) => ListTile(
                        leading: const Icon(Icons.folder_outlined),
                        title: Text(p.name),
                        subtitle: Text('${p.videoIds.length} 本'),
                        onTap: () => context.push(
                          AppRoutes.playlistDetail,
                          extra: p.id,
                        ),
                      ),
                    )
                    .toList(),
              );
            },
          ),
          const _SectionHeader(title: 'マイプレイリスト'),
          user.when(
            loading: () => const _LoadingTile(),
            error: (_, _) => const ListTile(title: Text('読み込みに失敗')),
            data: (items) {
              if (items.isEmpty) {
                return const ListTile(
                  title: Text('プレイリストがありません'),
                  subtitle: Text('右上の + から作成できます'),
                );
              }
              return Column(
                children: items
                    .map(
                      (p) => ListTile(
                        leading: const Icon(Icons.playlist_play),
                        title: Text(p.name),
                        subtitle: Text('${p.videoIds.length} 本'),
                        onTap: () => context.push(
                          AppRoutes.playlistDetail,
                          extra: p.id,
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () async {
                            await ref
                                .read(playlistActionsProvider)
                                .delete(p.id);
                          },
                        ),
                      ),
                    )
                    .toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Future<void> _createPlaylist(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('プレイリストを作成'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: '名前'),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('キャンセル'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('作成'),
          ),
        ],
      ),
    );
    if (name == null || name.isEmpty) {
      return;
    }
    await ref.read(playlistActionsProvider).create(name);
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(title, style: Theme.of(context).textTheme.titleSmall),
    );
  }
}

class _LoadingTile extends StatelessWidget {
  const _LoadingTile();

  @override
  Widget build(BuildContext context) {
    return const ListTile(
      title: Center(child: CircularProgressIndicator()),
    );
  }
}
