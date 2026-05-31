import 'dart:typed_data';

/// メモリ内サムネイルキャッシュ（最大 [maxEntries] 件）。
class ThumbnailCache {
  ThumbnailCache._();

  static const int maxEntries = 120;
  static final Map<String, Uint8List> _cache = <String, Uint8List>{};
  static final List<String> _order = <String>[];

  static Uint8List? get(String key) => _cache[key];

  static void put(String key, Uint8List bytes) {
    if (_cache.containsKey(key)) {
      _order.remove(key);
    }
    _cache[key] = bytes;
    _order.add(key);
    while (_order.length > maxEntries) {
      final oldest = _order.removeAt(0);
      _cache.remove(oldest);
    }
  }

  static void remove(String key) {
    _cache.remove(key);
    _order.remove(key);
  }
}
