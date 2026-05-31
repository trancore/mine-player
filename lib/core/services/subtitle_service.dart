import 'dart:io';

import 'package:path/path.dart' as p;

/// 外部字幕（.srt / .vtt）の検出。
class SubtitleService {
  static const _extensions = ['.srt', '.vtt'];

  /// 同名の字幕ファイルを検索。見つからなければ null。
  static Future<String?> findSiblingSubtitle(String videoPath) async {
    final dir = p.dirname(videoPath);
    final base = p.basenameWithoutExtension(videoPath);

    for (final ext in _extensions) {
      final candidate = p.join(dir, '$base$ext');
      if (await File(candidate).exists()) {
        return candidate;
      }
    }
    return null;
  }

  static String toFileUri(String path) {
    if (path.startsWith('file://')) {
      return path;
    }
    return Uri.file(path).toString();
  }
}
