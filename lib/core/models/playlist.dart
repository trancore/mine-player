enum PlaylistType { user, recent, folder }

class Playlist {
  const Playlist({
    required this.id,
    required this.name,
    required this.type,
    this.folderPath,
    this.videoIds = const [],
  });

  final String id;
  final String name;
  final PlaylistType type;
  final String? folderPath;
  final List<String> videoIds;

  bool get isUser => type == PlaylistType.user;
  bool get isRecent => type == PlaylistType.recent;
  bool get isFolder => type == PlaylistType.folder;

  Playlist copyWith({
    String? id,
    String? name,
    PlaylistType? type,
    String? folderPath,
    List<String>? videoIds,
  }) {
    return Playlist(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      folderPath: folderPath ?? this.folderPath,
      videoIds: videoIds ?? this.videoIds,
    );
  }
}
