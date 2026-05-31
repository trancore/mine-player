import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/video_item.dart';
import '../repositories/library_repository.dart';

final videoListProvider =
    AsyncNotifierProvider<VideoListNotifier, List<VideoItem>>(
  VideoListNotifier.new,
);

class VideoListNotifier extends AsyncNotifier<List<VideoItem>> {
  @override
  Future<List<VideoItem>> build() {
    return ref.read(libraryRepositoryProvider).loadAllVideos();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(libraryRepositoryProvider).loadAllVideos(),
    );
  }
}
