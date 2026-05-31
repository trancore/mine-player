import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../models/playlist.dart';
import '../providers/shared_preferences_provider.dart';

final playlistRepositoryProvider = Provider<PlaylistRepository>((ref) {
  return PlaylistRepository(ref.watch(sharedPreferencesProvider));
});

class PlaylistRepository {
  PlaylistRepository(this._prefs);

  final SharedPreferences _prefs;
  static const _key = 'user_playlists_v1';
  final _uuid = const Uuid();

  Future<List<Playlist>> getUserPlaylists() async {
    final raw = _prefs.getString(_key);
    if (raw == null) {
      return [];
    }
    final list = jsonDecode(raw) as List<dynamic>;
    return list.map((e) {
      final map = e as Map<String, dynamic>;
      return Playlist(
        id: map['id'] as String,
        name: map['name'] as String,
        type: PlaylistType.user,
        videoIds: (map['videoIds'] as List<dynamic>).cast<String>(),
      );
    }).toList();
  }

  Future<void> _saveUserPlaylists(List<Playlist> playlists) async {
    final data = playlists
        .map(
          (p) => {
            'id': p.id,
            'name': p.name,
            'videoIds': p.videoIds,
          },
        )
        .toList();
    await _prefs.setString(_key, jsonEncode(data));
  }

  Future<Playlist> createPlaylist(String name) async {
    final playlists = await getUserPlaylists();
    final playlist = Playlist(
      id: _uuid.v4(),
      name: name,
      type: PlaylistType.user,
    );
    playlists.add(playlist);
    await _saveUserPlaylists(playlists);
    return playlist;
  }

  Future<void> renamePlaylist(String id, String name) async {
    final playlists = await getUserPlaylists();
    final index = playlists.indexWhere((p) => p.id == id);
    if (index < 0) {
      return;
    }
    playlists[index] = playlists[index].copyWith(name: name);
    await _saveUserPlaylists(playlists);
  }

  Future<void> deletePlaylist(String id) async {
    final playlists = await getUserPlaylists();
    playlists.removeWhere((p) => p.id == id);
    await _saveUserPlaylists(playlists);
  }

  Future<void> setVideoIds(String playlistId, List<String> videoIds) async {
    final playlists = await getUserPlaylists();
    final index = playlists.indexWhere((p) => p.id == playlistId);
    if (index < 0) {
      return;
    }
    playlists[index] = playlists[index].copyWith(videoIds: videoIds);
    await _saveUserPlaylists(playlists);
  }

  Future<void> addVideo(String playlistId, String videoId) async {
    final playlists = await getUserPlaylists();
    final index = playlists.indexWhere((p) => p.id == playlistId);
    if (index < 0) {
      return;
    }
    final ids = [...playlists[index].videoIds];
    if (!ids.contains(videoId)) {
      ids.add(videoId);
    }
    playlists[index] = playlists[index].copyWith(videoIds: ids);
    await _saveUserPlaylists(playlists);
  }

  Future<void> removeVideoFromAllPlaylists(String videoId) async {
    final playlists = await getUserPlaylists();
    var changed = false;
    for (var i = 0; i < playlists.length; i++) {
      final ids = playlists[i].videoIds;
      if (ids.contains(videoId)) {
        playlists[i] = playlists[i].copyWith(
          videoIds: ids.where((id) => id != videoId).toList(),
        );
        changed = true;
      }
    }
    if (changed) {
      await _saveUserPlaylists(playlists);
    }
  }
}
