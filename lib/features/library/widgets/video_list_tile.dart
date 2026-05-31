import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/playback_thresholds.dart';
import '../../../core/models/video_item.dart';
import '../../../core/utils/duration_format.dart';
import '../../../core/utils/file_format.dart';
import '../../../core/widgets/video_thumbnail.dart';
import '../providers/library_provider.dart';

class VideoListTile extends ConsumerWidget {
  const VideoListTile({
    required this.video,
    required this.onTap,
    this.onAddToPlaylist,
    super.key,
  });

  final VideoItem video;
  final VoidCallback onTap;
  final VoidCallback? onAddToPlaylist;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final savedPosition = ref.watch(savedPositionProvider(video.id));
    final cachedDuration = ref.watch(cachedDurationProvider(video.id));
    final effectiveDuration = video.duration.inMilliseconds > 0
        ? video.duration
        : cachedDuration.maybeWhen(
            data: (d) => d ?? Duration.zero,
            orElse: () => Duration.zero,
          );
    final dateFormat = DateFormat('yyyy/MM/dd HH:mm');

    final meta = <String>[
      if (effectiveDuration.inMilliseconds > 0)
        formatDuration(effectiveDuration),
      formatFileSize(video.fileSize),
      if (video.modifiedAt != null) dateFormat.format(video.modifiedAt!),
    ].join(' · ');

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(
          width: 96,
          height: 54,
          child: VideoThumbnail(video: video),
        ),
      ),
      title: Text(
        video.title,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(meta, maxLines: 2, overflow: TextOverflow.ellipsis),
      trailing: savedPosition.when(
        data: (position) => _TrailingBadge(
          position: position,
          duration: effectiveDuration,
        ),
        loading: () => const Icon(Icons.play_circle_outline),
        error: (_, _) => const Icon(Icons.play_circle_outline),
      ),
      onTap: onTap,
      onLongPress: onAddToPlaylist,
    );
  }
}

class _TrailingBadge extends StatelessWidget {
  const _TrailingBadge({required this.position, required this.duration});

  final Duration? position;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    if (!PlaybackThresholds.hasResumeProgress(position)) {
      return const Icon(Icons.play_circle_outline);
    }
    final progress = duration.inMilliseconds > 0
        ? position!.inMilliseconds / duration.inMilliseconds
        : 0.0;
    final theme = Theme.of(context);
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          width: 28,
          height: 28,
          child: CircularProgressIndicator(
            value: progress.clamp(0.0, 1.0),
            strokeWidth: 3,
          ),
        ),
        const SizedBox(height: 4),
        Text('続き', style: theme.textTheme.labelSmall),
      ],
    );
  }
}
