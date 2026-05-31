import 'package:flutter_test/flutter_test.dart';
import 'package:mineplayer/core/utils/playback_resume.dart';

void main() {
  group('resumeSeekTarget', () {
    test('保存位置なしは null', () {
      expect(
        resumeSeekTarget(
          savedPosition: null,
          totalDuration: const Duration(hours: 1),
        ),
        isNull,
      );
    });

    test('5秒未満は null', () {
      expect(
        resumeSeekTarget(
          savedPosition: const Duration(seconds: 4),
          totalDuration: const Duration(hours: 1),
        ),
        isNull,
      );
    });

    test('10分保存 + 1時間動画は 10分', () {
      expect(
        resumeSeekTarget(
          savedPosition: const Duration(minutes: 10),
          totalDuration: const Duration(hours: 1),
        ),
        const Duration(minutes: 10),
      );
    });

    test('終了8秒手前 + 1時間動画は null', () {
      const total = Duration(hours: 1);
      expect(
        resumeSeekTarget(
          savedPosition: total - const Duration(seconds: 8),
          totalDuration: total,
        ),
        isNull,
      );
    });

    test('duration 不明 + 5分以上保存は保存位置', () {
      expect(
        resumeSeekTarget(
          savedPosition: const Duration(minutes: 5),
          totalDuration: Duration.zero,
        ),
        const Duration(minutes: 5),
      );
    });

    test('終了10秒ちょうどは null', () {
      const total = Duration(hours: 1);
      expect(
        resumeSeekTarget(
          savedPosition: total - const Duration(seconds: 10),
          totalDuration: total,
        ),
        isNull,
      );
    });
  });
}
