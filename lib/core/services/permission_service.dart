import 'dart:io';

import 'package:permission_handler/permission_handler.dart';
import 'package:photo_manager/photo_manager.dart';

/// 動画ライブラリへのアクセス権限を扱う。
class PermissionService {
  Future<bool> requestVideoAccess() async {
    if (!Platform.isAndroid) {
      return false;
    }

    final videos = await Permission.videos.request();
    if (videos.isGranted) {
      return true;
    }

    final photos = await Permission.photos.request();
    if (photos.isGranted || photos.isLimited) {
      return true;
    }

    final storage = await Permission.storage.request();
    if (storage.isGranted) {
      return true;
    }

    final pmState = await PhotoManager.requestPermissionExtend();
    return pmState.hasAccess;
  }

  Future<bool> hasVideoAccess() async {
    if (!Platform.isAndroid) {
      return false;
    }

    final videos = await Permission.videos.status;
    if (videos.isGranted) {
      return true;
    }

    final photos = await Permission.photos.status;
    if (photos.isGranted || photos.isLimited) {
      return true;
    }

    final storage = await Permission.storage.status;
    if (storage.isGranted) {
      return true;
    }

    final pmState = await PhotoManager.requestPermissionExtend(
      requestOption: const PermissionRequestOption(
        androidPermission: AndroidPermission(
          type: RequestType.video,
          mediaLocation: false,
        ),
      ),
    );
    return pmState.hasAccess;
  }
}
