import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:photo_manager/photo_manager.dart';

import '../models/video_item.dart';
import '../repositories/manual_video_repository.dart';
import '../repositories/playback_progress_repository.dart';
import '../repositories/playlist_repository.dart';
import '../repositories/video_metadata_repository.dart';
import '../repositories/watch_history_repository.dart';
import 'thumbnail_cache.dart';

final videoDeleteServiceProvider = Provider<VideoDeleteService>((ref) {
  return VideoDeleteService(
    ref.watch(manualVideoRepositoryProvider),
    ref.watch(playbackProgressRepositoryProvider),
    ref.watch(videoMetadataRepositoryProvider),
    ref.watch(watchHistoryRepositoryProvider),
    ref.watch(playlistRepositoryProvider),
  );
});

/// 動画ファイルの削除と関連データのクリーンアップを行う。
class VideoDeleteService {
  VideoDeleteService(
    this._manual,
    this._progress,
    this._metadata,
    this._history,
    this._playlists,
  );

  final ManualVideoRepository _manual;
  final PlaybackProgressRepository _progress;
  final VideoMetadataRepository _metadata;
  final WatchHistoryRepository _history;
  final PlaylistRepository _playlists;

  Future<bool> delete(VideoItem video) async {
    final deleted = await _deleteFile(video);
    if (!deleted) {
      return false;
    }

    await _cleanupRelatedData(video);
    return true;
  }

  Future<bool> _deleteFile(VideoItem video) async {
    switch (video.source) {
      case VideoSource.mediaStore:
        return _deleteMediaStore(video);
      case VideoSource.manual:
        return _deleteManual(video);
      case VideoSource.directory:
        return _deleteDirectoryFile(video);
    }
  }

  Future<bool> _deleteMediaStore(VideoItem video) async {
    final deleted = await PhotoManager.editor.deleteWithIds([video.id]);
    return deleted.contains(video.id);
  }

  Future<bool> _deleteManual(VideoItem video) async {
    try {
      final file = File(video.filePath);
      if (await file.exists()) {
        await file.delete();
      }
      await _manual.removePath(video.filePath);
      return true;
    } on FileSystemException {
      return false;
    }
  }

  Future<bool> _deleteDirectoryFile(VideoItem video) async {
    try {
      final file = File(video.filePath);
      if (!await file.exists()) {
        return true;
      }
      await file.delete();
      return true;
    } on FileSystemException {
      return false;
    }
  }

  Future<void> _cleanupRelatedData(VideoItem video) async {
    await Future.wait([
      _progress.clearPosition(video.id),
      _metadata.clearDuration(video.id),
      _history.removeVideo(video.id),
      _playlists.removeVideoFromAllPlaylists(video.id),
    ]);
    if (video.isMediaStore) {
      ThumbnailCache.remove(video.id);
    }
  }
}
