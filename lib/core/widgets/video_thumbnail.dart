import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';

import '../models/video_item.dart';
import '../services/thumbnail_cache.dart';

/// 動画のサムネイル。MediaStore 由来は photo_manager、それ以外はプレースホルダー。
class VideoThumbnail extends StatelessWidget {
  const VideoThumbnail({
    required this.video,
    this.fit = BoxFit.cover,
    super.key,
  });

  final VideoItem video;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    if (!video.isMediaStore) {
      return _Placeholder(fit: fit);
    }

    return FutureBuilder<AssetEntity?>(
      future: AssetEntity.fromId(video.id),
      builder: (context, snapshot) {
        final entity = snapshot.data;
        if (entity == null) {
          return _Placeholder(fit: fit);
        }
        return _CachedThumbnailLoader(
          assetId: video.id,
          entity: entity,
          fit: fit,
        );
      },
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.fit});

  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Center(
        child: Icon(
          Icons.movie_outlined,
          size: fit == BoxFit.cover ? 32 : 48,
        ),
      ),
    );
  }
}

class _CachedThumbnailLoader extends StatefulWidget {
  const _CachedThumbnailLoader({
    required this.assetId,
    required this.entity,
    required this.fit,
  });

  final String assetId;
  final AssetEntity entity;
  final BoxFit fit;

  @override
  State<_CachedThumbnailLoader> createState() => _CachedThumbnailLoaderState();
}

class _CachedThumbnailLoaderState extends State<_CachedThumbnailLoader> {
  static const _thumbSize = ThumbnailSize(256, 256);
  Uint8List? _bytes;

  @override
  void initState() {
    super.initState();
    final cached = ThumbnailCache.get(widget.assetId);
    if (cached != null) {
      _bytes = cached;
    } else {
      unawaited(_load());
    }
  }

  Future<void> _load() async {
    final data = await widget.entity.thumbnailDataWithSize(_thumbSize);
    if (!mounted || data == null) {
      return;
    }
    ThumbnailCache.put(widget.assetId, data);
    setState(() => _bytes = data);
  }

  @override
  Widget build(BuildContext context) {
    final bytes = _bytes;
    if (bytes == null) {
      return const Center(
        child: SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }
    return Image.memory(
      bytes,
      fit: widget.fit,
      gaplessPlayback: true,
      errorBuilder: (_, _, _) => const Icon(Icons.broken_image_outlined),
    );
  }
}
