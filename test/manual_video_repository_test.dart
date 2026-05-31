import 'package:flutter_test/flutter_test.dart';
import 'package:mineplayer/core/repositories/manual_video_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ManualVideoRepository', () {
    test('removePath は指定パスを一覧から除去する', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final repo = ManualVideoRepository(prefs);

      await repo.addPaths(['/storage/a.mp4', '/storage/b.mp4']);
      await repo.removePath('/storage/a.mp4');

      final paths = await repo.getPaths();
      expect(paths, ['/storage/b.mp4']);
    });

    test('removePath は存在しないパスでは変更しない', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final repo = ManualVideoRepository(prefs);

      await repo.addPaths(['/storage/a.mp4']);
      await repo.removePath('/storage/missing.mp4');

      final paths = await repo.getPaths();
      expect(paths, ['/storage/a.mp4']);
    });
  });
}
