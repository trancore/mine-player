import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/library_preferences.dart';
import '../../core/models/video_item.dart';
import '../../core/navigation/player_navigation.dart';
import 'providers/library_provider.dart';
import 'widgets/add_library_sheet.dart';
import 'widgets/video_action_sheet.dart';
import 'widgets/video_grid_tile.dart';
import 'widgets/video_list_tile.dart';

class LibraryScreen extends ConsumerWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final videos = ref.watch(filteredVideoListProvider);
    final prefs = ref.watch(libraryPreferencesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('ライブラリ'),
        actions: [
          IconButton(
            tooltip: prefs.gridView ? 'リスト表示' : 'グリッド表示',
            onPressed: () =>
                ref.read(libraryPreferencesProvider.notifier).toggleGridView(),
            icon: Icon(prefs.gridView ? Icons.view_list : Icons.grid_view),
          ),
          PopupMenuButton<VideoSortField>(
            tooltip: '並び替え',
            onSelected: (field) =>
                ref.read(libraryPreferencesProvider.notifier).setSort(field),
            itemBuilder: (context) => [
              _sortItem('タイトル', VideoSortField.title, prefs),
              _sortItem('更新日時', VideoSortField.modifiedAt, prefs),
              _sortItem('再生時間', VideoSortField.duration, prefs),
              _sortItem('最終視聴', VideoSortField.lastWatched, prefs),
            ],
            icon: const Icon(Icons.sort),
          ),
          IconButton(
            onPressed: () => ref.read(videoListProvider.notifier).refresh(),
            icon: const Icon(Icons.refresh),
            tooltip: '再読み込み',
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: SearchBar(
              hintText: 'タイトルまたは形式（mp4 など）',
              onChanged: (q) =>
                  ref.read(libraryPreferencesProvider.notifier).setSearch(q),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: VideoFilter.values.map((filter) {
                final selected = prefs.filter == filter;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(_filterLabel(filter)),
                    selected: selected,
                    onSelected: (_) => ref
                        .read(libraryPreferencesProvider.notifier)
                        .setFilter(filter),
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: videos.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => _ErrorBody(
                onRetry: () => ref.read(videoListProvider.notifier).refresh(),
              ),
              data: (items) {
                if (items.isEmpty) {
                  return const Center(child: Text('該当する動画がありません'));
                }
                return RefreshIndicator(
                  onRefresh: () =>
                      ref.read(videoListProvider.notifier).refresh(),
                  child: prefs.gridView
                      ? _GridView(
                          items: items,
                          onTap: (v) => openPlayer(
                            context,
                            queue: items,
                            video: v,
                          ),
                          onLongPress: (v) =>
                              showVideoActionSheet(context, ref, v, queue: items),
                        )
                      : ListView.separated(
                          itemCount: items.length,
                          separatorBuilder: (_, _) =>
                              const Divider(height: 1),
                          itemBuilder: (context, index) {
                            final video = items[index];
                            return VideoListTile(
                              video: video,
                              onTap: () => openPlayer(
                                context,
                                queue: items,
                                video: video,
                              ),
                              onAddToPlaylist: () =>
                                  showVideoActionSheet(
                                    context,
                                    ref,
                                    video,
                                    queue: items,
                                  ),
                            );
                          },
                        ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showAddLibrarySheet(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('追加'),
      ),
    );
  }

  PopupMenuItem<VideoSortField> _sortItem(
    String label,
    VideoSortField field,
    LibraryPreferences prefs,
  ) {
    final mark = prefs.sortField == field
        ? (prefs.sortAscending ? ' ↑' : ' ↓')
        : '';
    return PopupMenuItem(value: field, child: Text('$label$mark'));
  }

  String _filterLabel(VideoFilter filter) => switch (filter) {
        VideoFilter.all => 'すべて',
        VideoFilter.unwatched => '未視聴',
        VideoFilter.inProgress => '途中',
      };
}

class _GridView extends StatelessWidget {
  const _GridView({
    required this.items,
    required this.onTap,
    required this.onLongPress,
  });

  final List<VideoItem> items;
  final void Function(VideoItem) onTap;
  final void Function(VideoItem) onLongPress;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.85,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final video = items[index];
        return VideoGridTile(
          video: video,
          onTap: () => onTap(video),
          onLongPress: () => onLongPress(video),
        );
      },
    );
  }
}

class _ErrorBody extends StatelessWidget {
  const _ErrorBody({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              '動画の読み込みに失敗しました',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('再試行'),
            ),
          ],
        ),
      ),
    );
  }
}
