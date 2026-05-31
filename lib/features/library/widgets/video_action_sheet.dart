import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/playback_thresholds.dart';
import '../../../core/models/video_item.dart';
import '../../../core/navigation/player_navigation.dart';
import '../../playlist/widgets/add_to_playlist_sheet.dart';
import '../providers/library_provider.dart';

/// 動画の長押しメニュー（最初から再生・プレイリスト追加・削除）を表示する。
Future<void> showVideoActionSheet(
  BuildContext context,
  WidgetRef ref,
  VideoItem video, {
  required List<VideoItem> queue,
}) {
  return showModalBottomSheet<void>(
    context: context,
    builder: (sheetContext) => SafeArea(
      child: Consumer(
        builder: (context, ref, _) {
          final savedPosition = ref.watch(savedPositionProvider(video.id));
          final canPlayFromBeginning = savedPosition.maybeWhen(
            data: PlaybackThresholds.hasResumeProgress,
            orElse: () => false,
          );

          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (canPlayFromBeginning)
                ListTile(
                  leading: const Icon(Icons.replay),
                  title: const Text('最初から再生する'),
                  onTap: () async {
                    Navigator.pop(sheetContext);
                    await ref
                        .read(videoActionsProvider)
                        .playFromBeginning(video);
                    if (!context.mounted) {
                      return;
                    }
                    openPlayer(context, queue: queue, video: video);
                  },
                ),
              ListTile(
                leading: const Icon(Icons.playlist_add),
                title: const Text('プレイリストに追加'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  showModalBottomSheet<void>(
                    context: context,
                    builder: (context) => AddToPlaylistSheet(videoId: video.id),
                  );
                },
              ),
              ListTile(
                leading: Icon(
                  Icons.delete_outline,
                  color: Theme.of(sheetContext).colorScheme.error,
                ),
                title: Text(
                  '削除',
                  style:
                      TextStyle(color: Theme.of(sheetContext).colorScheme.error),
                ),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _confirmDelete(context, ref, video);
                },
              ),
            ],
          );
        },
      ),
    ),
  );
}

Future<void> _confirmDelete(
  BuildContext context,
  WidgetRef ref,
  VideoItem video,
) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('動画を削除'),
      content: Text(
        '「${video.title}」を端末から削除します。この操作は取り消せません。',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('キャンセル'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          style: TextButton.styleFrom(
            foregroundColor: Theme.of(dialogContext).colorScheme.error,
          ),
          child: const Text('削除'),
        ),
      ],
    ),
  );

  if (confirmed != true || !context.mounted) {
    return;
  }

  final ok = await ref.read(videoActionsProvider).deleteVideo(video);
  if (!context.mounted) {
    return;
  }

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        ok ? '動画を削除しました' : '削除に失敗しました。ストレージへのアクセス権限を確認してください。',
      ),
    ),
  );
}
