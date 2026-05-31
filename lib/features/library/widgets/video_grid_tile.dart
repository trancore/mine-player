import 'package:flutter/material.dart';

import '../../../core/models/video_item.dart';
import '../../../core/widgets/video_thumbnail.dart';

/// グリッド表示用の動画カード。
class VideoGridTile extends StatelessWidget {
  const VideoGridTile({
    required this.video,
    required this.onTap,
    required this.onLongPress,
    super.key,
  });

  final VideoItem video;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: VideoThumbnail(video: video),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text(
                video.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
