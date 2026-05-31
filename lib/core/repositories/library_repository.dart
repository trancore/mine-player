import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/video_item.dart';
import 'directory_video_repository.dart';
import 'manual_video_repository.dart';
import 'video_metadata_repository.dart';
import 'video_repository.dart';

final libraryRepositoryProvider = Provider<LibraryRepository>((ref) {
  return LibraryRepository(
    ref.watch(videoRepositoryProvider),
    ref.watch(manualVideoRepositoryProvider),
    ref.watch(directoryVideoRepositoryProvider),
    ref.watch(videoMetadataRepositoryProvider),
  );
});

/// MediaStore + 手動追加 + 指定フォルダを統合したライブラリ。
class LibraryRepository {
  LibraryRepository(
    this._mediaStore,
    this._manual,
    this._directories,
    this._metadata,
  );

  final VideoRepository _mediaStore;
  final ManualVideoRepository _manual;
  final DirectoryVideoRepository _directories;
  final VideoMetadataRepository _metadata;

  Future<List<VideoItem>> loadAllVideos() async {
    final byPath = <String, VideoItem>{};

    try {
      final media = await _mediaStore.loadVideos();
      for (final item in media) {
        byPath[item.filePath] = item;
      }
    } on VideoAccessDeniedException {
      // 指定フォルダ・手動追加のみでも一覧を表示する
    }

    for (final item in await _manual.loadManualVideos()) {
      byPath[item.filePath] = item;
    }
    for (final item in await _directories.loadVideos()) {
      byPath[item.filePath] = item;
    }

    final merged = <VideoItem>[];
    for (final item in byPath.values) {
      merged.add(await _applyCachedDuration(item));
    }
    return merged;
  }

  Future<VideoItem> _applyCachedDuration(VideoItem item) async {
    if (item.duration.inMilliseconds > 0) {
      return item;
    }
    final cached = await _metadata.getCachedDuration(item.id);
    if (cached != null) {
      return item.copyWith(duration: cached);
    }
    return item;
  }
}
