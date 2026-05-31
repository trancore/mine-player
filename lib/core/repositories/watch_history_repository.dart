import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../providers/shared_preferences_provider.dart';

final watchHistoryRepositoryProvider = Provider<WatchHistoryRepository>((ref) {
  return WatchHistoryRepository(ref.watch(sharedPreferencesProvider));
});

class WatchHistoryEntry {
  const WatchHistoryEntry({
    required this.videoId,
    required this.lastWatchedAt,
    required this.positionMs,
  });

  final String videoId;
  final DateTime lastWatchedAt;
  final int positionMs;

  Map<String, dynamic> toJson() => {
        'videoId': videoId,
        'lastWatchedAt': lastWatchedAt.toIso8601String(),
        'positionMs': positionMs,
      };

  factory WatchHistoryEntry.fromJson(Map<String, dynamic> json) {
    return WatchHistoryEntry(
      videoId: json['videoId'] as String,
      lastWatchedAt: DateTime.parse(json['lastWatchedAt'] as String),
      positionMs: json['positionMs'] as int? ?? 0,
    );
  }
}

/// 視聴履歴（最近見たプレイリスト用）。
class WatchHistoryRepository {
  WatchHistoryRepository(this._prefs);

  final SharedPreferences _prefs;
  static const _key = 'watch_history_v1';
  static const maxEntries = 50;

  Future<List<WatchHistoryEntry>> getEntries() async {
    final raw = _prefs.getString(_key);
    if (raw == null) {
      return [];
    }
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => WatchHistoryEntry.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Map<String, DateTime>> getLastWatchedAtByVideoId() async {
    final entries = await getEntries();
    return {for (final e in entries) e.videoId: e.lastWatchedAt};
  }

  Future<DateTime?> getLastWatchedAt(String videoId) async {
    final entries = await getEntries();
    for (final entry in entries) {
      if (entry.videoId == videoId) {
        return entry.lastWatchedAt;
      }
    }
    return null;
  }

  Future<void> recordWatch(String videoId, Duration position) async {
    final entries = await getEntries();
    final filtered =
        entries.where((e) => e.videoId != videoId).toList(growable: true);
    filtered.insert(
      0,
      WatchHistoryEntry(
        videoId: videoId,
        lastWatchedAt: DateTime.now(),
        positionMs: position.inMilliseconds,
      ),
    );
    if (filtered.length > maxEntries) {
      filtered.removeRange(maxEntries, filtered.length);
    }
    await _prefs.setString(
      _key,
      jsonEncode(filtered.map((e) => e.toJson()).toList()),
    );
  }

  Future<List<String>> getRecentVideoIds({int limit = maxEntries}) async {
    final entries = await getEntries();
    return entries.take(limit).map((e) => e.videoId).toList();
  }

  Future<void> removeVideo(String videoId) async {
    final entries = await getEntries();
    final filtered = entries.where((e) => e.videoId != videoId).toList();
    if (filtered.length == entries.length) {
      return;
    }
    await _prefs.setString(
      _key,
      jsonEncode(filtered.map((e) => e.toJson()).toList()),
    );
  }
}
