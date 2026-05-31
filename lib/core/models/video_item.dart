import 'package:path/path.dart' as p;

enum VideoSource { mediaStore, manual, directory }

/// 端末内の動画1件を表すモデル。
class VideoItem {
  const VideoItem({
    required this.id,
    required this.title,
    required this.filePath,
    required this.duration,
    required this.source,
    this.fileSize,
    this.modifiedAt,
  });

  /// mediaStore: AssetEntity.id / manual: file:{path}
  final String id;
  final String title;
  final String filePath;
  final Duration duration;
  final VideoSource source;
  final int? fileSize;
  final DateTime? modifiedAt;

  String get folderPath => p.dirname(filePath);
  String get fileName => p.basename(filePath);
  bool get isMediaStore => source == VideoSource.mediaStore;

  static String idFromPath(String path) => 'file:$path';

  VideoItem copyWith({
    String? id,
    String? title,
    String? filePath,
    Duration? duration,
    VideoSource? source,
    int? fileSize,
    DateTime? modifiedAt,
  }) {
    return VideoItem(
      id: id ?? this.id,
      title: title ?? this.title,
      filePath: filePath ?? this.filePath,
      duration: duration ?? this.duration,
      source: source ?? this.source,
      fileSize: fileSize ?? this.fileSize,
      modifiedAt: modifiedAt ?? this.modifiedAt,
    );
  }
}
