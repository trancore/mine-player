import '../models/video_item.dart';

/// 対応する動画ファイルの拡張子（小文字・先頭ドット付き）。
/// 長い拡張子を先に並べる（`endsWith` 判定用）。
const List<String> videoFileExtensions = [
  '.webm',
  '.mkv',
  '.mp4',
  '.m4v',
  '.mov',
  '.avi',
  '.wmv',
  '.flv',
  '.3gp',
  '.m2ts',
  '.mts',
];

/// 拡張子名のみ（ドットなし）。検索で形式指定するときに使用。
/// `.ts` は TypeScript（`.d.ts` 等）と衝突するため含めない。
const Set<String> videoExtensionNames = {
  'mp4',
  'mkv',
  'webm',
  'avi',
  'mov',
  'm4v',
  '3gp',
  'm2ts',
  'mts',
  'flv',
  'wmv',
};

/// 動画として扱わないサフィックス（TypeScript 等）。
const List<String> nonVideoSuffixes = [
  '.d.ts',
  '.d.mts',
  '.d.cts',
  '.d.tsx',
  '.test.ts',
  '.spec.ts',
  '.srt',
  '.vtt',
  '.ass',
  '.ssa',
  '.json',
  '.xml',
  '.html',
  '.css',
  '.js',
  '.mjs',
  '.cjs',
  '.dart',
  '.md',
  '.txt',
];

/// パス末尾が [suffix] で終わるか（大文字小文字無視）。
bool _endsWithSuffix(String lowerPath, String suffix) {
  return lowerPath.endsWith(suffix.toLowerCase());
}

/// 認識された動画拡張子（`.mp4` など）。該当しなければ null。
String? recognizedVideoExtension(String path) {
  final lower = path.toLowerCase();

  for (final denied in nonVideoSuffixes) {
    if (_endsWithSuffix(lower, denied)) {
      return null;
    }
  }

  for (final ext in videoFileExtensions) {
    if (_endsWithSuffix(lower, ext)) {
      return ext;
    }
  }
  return null;
}

/// パスが対応動画形式かどうか。
bool isVideoFilePath(String path) => recognizedVideoExtension(path) != null;

/// 拡張子名（ドットなし、小文字）。例: `sample.mp4` → `mp4`
String videoExtensionName(String path) {
  return recognizedVideoExtension(path)?.replaceFirst('.', '') ?? '';
}

/// ライブラリ検索。クエリが動画形式名のときは形式で絞り込み、それ以外はタイトル。
bool matchesVideoSearch(VideoItem item, String query) {
  final q = query.trim().toLowerCase().replaceFirst('.', '');
  if (q.isEmpty) {
    return true;
  }
  if (!isVideoFilePath(item.filePath)) {
    return false;
  }
  if (videoExtensionNames.contains(q)) {
    return videoExtensionName(item.filePath) == q;
  }
  return item.title.toLowerCase().contains(q);
}

String formatFileSize(int? bytes) {
  if (bytes == null || bytes <= 0) {
    return '—';
  }
  const units = ['B', 'KB', 'MB', 'GB'];
  var size = bytes.toDouble();
  var unit = 0;
  while (size >= 1024 && unit < units.length - 1) {
    size /= 1024;
    unit++;
  }
  return '${size.toStringAsFixed(unit == 0 ? 0 : 1)} ${units[unit]}';
}
