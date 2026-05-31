import 'package:path/path.dart' as p;

/// パスからフォルダ名を取得する。ルートの場合はパス全体を返す。
String folderNameFromPath(String path) {
  final name = p.basename(p.dirname(path));
  return name.isEmpty ? path : name;
}
