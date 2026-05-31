import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/video_item.dart';
import '../providers/shared_preferences_provider.dart';
import '../utils/file_format.dart';

final manualVideoRepositoryProvider = Provider<ManualVideoRepository>((ref) {
  return ManualVideoRepository(ref.watch(sharedPreferencesProvider));
});

/// 手動追加した動画パスを保持する。
class ManualVideoRepository {
  ManualVideoRepository(this._prefs);

  final SharedPreferences _prefs;
  static const _key = 'manual_video_paths_v1';

  Future<List<String>> getPaths() async {
    final raw = _prefs.getString(_key);
    if (raw == null) {
      return [];
    }
    return (jsonDecode(raw) as List<dynamic>).cast<String>();
  }

  Future<void> addPaths(List<String> paths) async {
    final existing = await getPaths();
    final merged = {...existing, ...paths}.toList();
    await _prefs.setString(_key, jsonEncode(merged));
  }

  Future<void> addPath(String path) => addPaths([path]);

  Future<void> removePath(String path) async {
    final existing = await getPaths();
    final filtered = existing.where((p) => p != path).toList();
    if (filtered.length == existing.length) {
      return;
    }
    await _prefs.setString(_key, jsonEncode(filtered));
  }

  Future<List<VideoItem>> loadManualVideos() async {
    final paths = await getPaths();
    final items = <VideoItem>[];
    for (final path in paths) {
      if (!isVideoFilePath(path)) {
        continue;
      }
      final file = File(path);
      if (!await file.exists()) {
        continue;
      }
      final stat = await file.stat();
      items.add(
        VideoItem(
          id: VideoItem.idFromPath(path),
          title: p.basename(path),
          filePath: path,
          duration: Duration.zero,
          source: VideoSource.manual,
          fileSize: stat.size,
          modifiedAt: stat.modified,
        ),
      );
    }
    return items;
  }
}
