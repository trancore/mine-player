import '../constants/playback_thresholds.dart';
import '../models/library_preferences.dart';
import '../models/video_item.dart';
import 'file_format.dart';

/// 検索・フィルタ・ソートを一括適用する。
List<VideoItem> filterAndSortVideos({
  required List<VideoItem> videos,
  required LibraryPreferences prefs,
  required Map<String, Duration> positions,
  required Map<String, DateTime> lastWatchedAt,
}) {
  var result = videos.where((v) => isVideoFilePath(v.filePath)).toList();

  final query = prefs.searchQuery.trim();
  if (query.isNotEmpty) {
    result = result.where((v) => matchesVideoSearch(v, query)).toList();
  }

  switch (prefs.filter) {
    case VideoFilter.all:
      break;
    case VideoFilter.unwatched:
      result = result.where((v) {
        final pos = positions[v.id];
        if (pos == null) {
          return true;
        }
        return !PlaybackThresholds.isWatched(pos, v.duration);
      }).toList();
    case VideoFilter.inProgress:
      result = result.where((v) {
        final pos = positions[v.id];
        if (pos == null) {
          return false;
        }
        return PlaybackThresholds.isInProgress(pos, v.duration);
      }).toList();
  }

  int compare<T extends Comparable>(T a, T b) =>
      prefs.sortAscending ? a.compareTo(b) : b.compareTo(a);

  switch (prefs.sortField) {
    case VideoSortField.title:
      result.sort(
        (a, b) => compare(a.title.toLowerCase(), b.title.toLowerCase()),
      );
    case VideoSortField.modifiedAt:
      result.sort(
        (a, b) => compare(
          a.modifiedAt ?? PlaybackThresholds.epoch,
          b.modifiedAt ?? PlaybackThresholds.epoch,
        ),
      );
    case VideoSortField.duration:
      result.sort((a, b) => compare(a.duration, b.duration));
    case VideoSortField.lastWatched:
      result.sort((a, b) {
        final da = lastWatchedAt[a.id] ?? PlaybackThresholds.epoch;
        final db = lastWatchedAt[b.id] ?? PlaybackThresholds.epoch;
        return compare(da, db);
      });
  }

  return result;
}
