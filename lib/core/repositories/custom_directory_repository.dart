import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

import '../providers/shared_preferences_provider.dart';

final customDirectoryRepositoryProvider =
    Provider<CustomDirectoryRepository>((ref) {
  return CustomDirectoryRepository(ref.watch(sharedPreferencesProvider));
});

/// ユーザーが指定したローカル動画スキャン用ディレクトリ。
class CustomDirectoryRepository {
  CustomDirectoryRepository(this._prefs);

  final SharedPreferences _prefs;
  static const _keyV1 = 'custom_video_directories_v1';
  static const _keyV2 = 'custom_video_directories_v2';

  Future<List<String>> getPaths() async {
    await _migrateV2IfNeeded();
    final raw = _prefs.getString(_keyV1);
    if (raw == null) {
      return [];
    }
    return (jsonDecode(raw) as List<dynamic>).cast<String>();
  }

  /// v2（SAF URI 混在）からローカルパスのみ v1 へ移行する。
  Future<void> _migrateV2IfNeeded() async {
    if (_prefs.containsKey(_keyV1) || !_prefs.containsKey(_keyV2)) {
      return;
    }
    final raw = _prefs.getString(_keyV2);
    if (raw == null) {
      return;
    }
    final paths = <String>[];
    for (final entry in jsonDecode(raw) as List<dynamic>) {
      if (entry is! Map) {
        continue;
      }
      if (entry['kind'] == 'path' && entry['value'] is String) {
        paths.add(p.normalize(entry['value'] as String));
      }
    }
    await _prefs.setString(_keyV1, jsonEncode(paths));
    await _prefs.remove(_keyV2);
  }

  Future<void> addDirectory(String path) async {
    final normalized = p.normalize(path);
    final existing = await getPaths();
    if (existing.contains(normalized)) {
      return;
    }
    await _prefs.setString(
      _keyV1,
      jsonEncode([...existing, normalized]),
    );
  }

  Future<void> removeDirectory(String path) async {
    final normalized = p.normalize(path);
    final existing = await getPaths();
    await _prefs.setString(
      _keyV1,
      jsonEncode(existing.where((d) => d != normalized).toList()),
    );
  }
}
