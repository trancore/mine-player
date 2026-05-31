import 'package:flutter_test/flutter_test.dart';
import 'package:mineplayer/core/models/video_item.dart';
import 'package:mineplayer/core/utils/file_format.dart';

VideoItem _item(String path, {String? title}) {
  return VideoItem(
    id: 'id',
    title: title ?? path.split('/').last,
    filePath: path,
    duration: Duration.zero,
    source: VideoSource.manual,
  );
}

void main() {
  test('isVideoFilePath は動画拡張子のみ true', () {
    expect(isVideoFilePath('/a/movie.mp4'), isTrue);
    expect(isVideoFilePath('/a/sub.srt'), isFalse);
    expect(isVideoFilePath('/a/image.jpg'), isFalse);
  });

  test('isVideoFilePath は TypeScript 系を除外', () {
    expect(isVideoFilePath('/proj/types.d.ts'), isFalse);
    expect(isVideoFilePath('/proj/foo.test.ts'), isFalse);
    expect(isVideoFilePath('/proj/component.ts'), isFalse);
    expect(isVideoFilePath('/video/clip.m2ts'), isTrue);
    expect(isVideoFilePath('/video/movie.mts'), isTrue);
  });

  test('matchesVideoSearch は形式名で拡張子絞り込み', () {
    final mp4 = _item('/v/a.mp4');
    final mkv = _item('/v/b.mkv');
    expect(matchesVideoSearch(mp4, 'mp4'), isTrue);
    expect(matchesVideoSearch(mkv, 'mp4'), isFalse);
  });

  test('matchesVideoSearch は通常クエリでタイトル検索', () {
    final item = _item('/v/holiday.mp4', title: '夏休みの動画');
    expect(matchesVideoSearch(item, '夏休み'), isTrue);
    expect(matchesVideoSearch(item, 'mkv'), isFalse);
  });
}
