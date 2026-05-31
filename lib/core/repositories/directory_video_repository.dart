import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../models/video_item.dart';
import '../utils/file_format.dart';
import 'custom_directory_repository.dart';

final directoryVideoRepositoryProvider = Provider<DirectoryVideoRepository>(
  (ref) {
    return DirectoryVideoRepository(
      ref.watch(customDirectoryRepositoryProvider),
    );
  },
);

/// 登録フォルダを再帰的にスキャンして動画一覧を作る。
class DirectoryVideoRepository {
  DirectoryVideoRepository(this._directories);

  final CustomDirectoryRepository _directories;

  Future<List<VideoItem>> loadVideos() async {
    final dirs = await _directories.getPaths();
    if (dirs.isEmpty) {
      return [];
    }

    final seen = <String>{};
    final items = <VideoItem>[];

    for (final dirPath in dirs) {
      final dir = Directory(dirPath);
      if (!await dir.exists()) {
        continue;
      }
      await _scanDirectory(dir, items, seen);
    }

    items.sort(
      (a, b) => (b.modifiedAt ?? DateTime(0)).compareTo(
        a.modifiedAt ?? DateTime(0),
      ),
    );
    return items;
  }

  Future<void> _scanDirectory(
    Directory dir,
    List<VideoItem> items,
    Set<String> seen,
  ) async {
    try {
      await for (final entity in dir.list(
        recursive: true,
        followLinks: false,
      )) {
        if (entity is! File) {
          continue;
        }
        final filePath = p.normalize(entity.path);
        if (!isVideoFilePath(filePath) || !seen.add(filePath)) {
          continue;
        }
        try {
          final stat = await entity.stat();
          items.add(
            VideoItem(
              id: VideoItem.idFromPath(filePath),
              title: p.basename(filePath),
              filePath: filePath,
              duration: Duration.zero,
              source: VideoSource.directory,
              fileSize: stat.size,
              modifiedAt: stat.modified,
            ),
          );
        } on FileSystemException {
          continue;
        }
      }
    } on FileSystemException {
      return;
    }
  }
}
