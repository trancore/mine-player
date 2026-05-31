import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:photo_manager/photo_manager.dart';

import '../constants/playback_thresholds.dart';
import '../models/video_item.dart';
import '../services/permission_service.dart';
import '../utils/file_format.dart';

final permissionServiceProvider = Provider<PermissionService>(
  (ref) => PermissionService(),
);

final videoRepositoryProvider = Provider<VideoRepository>((ref) {
  return VideoRepository(ref.watch(permissionServiceProvider));
});

/// MediaStore（photo_manager）から動画一覧を取得する。
class VideoRepository {
  VideoRepository(this._permissionService);

  final PermissionService _permissionService;

  Future<List<VideoItem>> loadVideos() async {
    final granted = await _permissionService.requestVideoAccess();
    if (!granted) {
      throw const VideoAccessDeniedException();
    }

    final paths = await PhotoManager.getAssetPathList(
      onlyAll: true,
      type: RequestType.video,
    );
    if (paths.isEmpty) {
      return [];
    }

    final allVideos = paths.first;
    final assets = await allVideos.getAssetListRange(
      start: 0,
      end: await allVideos.assetCountAsync,
    );

    final items = <VideoItem>[];
    for (final asset in assets) {
      final file = await asset.file;
      if (file == null || !isVideoFilePath(file.path)) {
        continue;
      }

      items.add(
        VideoItem(
          id: asset.id,
          title: asset.title ?? p.basename(file.path),
          filePath: file.path,
          duration: Duration(seconds: asset.duration),
          source: VideoSource.mediaStore,
          fileSize: null,
          modifiedAt: asset.modifiedDateTime,
        ),
      );
    }

    items.sort(
      (a, b) => (b.modifiedAt ?? PlaybackThresholds.epoch).compareTo(
        a.modifiedAt ?? PlaybackThresholds.epoch,
      ),
    );
    return items;
  }
}

class VideoAccessDeniedException implements Exception {
  const VideoAccessDeniedException();
}
