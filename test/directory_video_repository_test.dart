import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mineplayer/core/repositories/custom_directory_repository.dart';
import 'package:mineplayer/core/repositories/directory_video_repository.dart';
import 'package:mineplayer/core/utils/file_format.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('登録フォルダ内の動画を再帰的に列挙する', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final dirRepo = CustomDirectoryRepository(prefs);
    final repo = DirectoryVideoRepository(dirRepo);

    final root = await Directory.systemTemp.createTemp('mineplayer_dir_test_');
    final nested = Directory('${root.path}/nested')..createSync(recursive: true);
    File('${root.path}/clip.mp4').writeAsStringSync('x');
    File('${nested.path}/note.d.ts').writeAsStringSync('not video');
    File('${nested.path}/movie.mkv').writeAsStringSync('x');

    await dirRepo.addDirectory(root.path);
    final videos = await repo.loadVideos();

    expect(videos.length, 2);
    expect(
      videos.map((v) => v.filePath).where(isVideoFilePath).length,
      2,
    );
    expect(
      videos.any((v) => v.filePath.endsWith('clip.mp4')),
      isTrue,
    );
    expect(
      videos.any((v) => v.filePath.endsWith('movie.mkv')),
      isTrue,
    );

    await root.delete(recursive: true);
  });
}
