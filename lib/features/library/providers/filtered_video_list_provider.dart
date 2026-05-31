import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/video_item.dart';
import '../../../core/providers/video_list_provider.dart';
import '../../../core/repositories/playback_progress_repository.dart';
import '../../../core/repositories/video_metadata_repository.dart';
import '../../../core/repositories/watch_history_repository.dart';
import '../../../core/utils/video_filter_sort.dart';
import 'library_preferences_provider.dart';

/// フィルタ・ソート・検索適用後の一覧。
final filteredVideoListProvider = FutureProvider<List<VideoItem>>((ref) async {
  final videos = await ref.watch(videoListProvider.future);
  final prefs = ref.watch(libraryPreferencesProvider);
  final positions =
      ref.read(playbackProgressRepositoryProvider).getAllPositions();
  final lastWatched =
      await ref.read(watchHistoryRepositoryProvider).getLastWatchedAtByVideoId();

  return filterAndSortVideos(
    videos: videos,
    prefs: prefs,
    positions: positions,
    lastWatchedAt: lastWatched,
  );
});

final savedPositionProvider = FutureProvider.family<Duration?, String>((
  ref,
  videoId,
) {
  return ref.read(playbackProgressRepositoryProvider).getPosition(videoId);
});

final cachedDurationProvider = FutureProvider.family<Duration?, String>((
  ref,
  videoId,
) {
  return ref.read(videoMetadataRepositoryProvider).getCachedDuration(videoId);
});
