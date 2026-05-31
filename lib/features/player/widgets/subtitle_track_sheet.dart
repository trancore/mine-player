import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart';

import '../../../core/models/subtitle_selection.dart';

/// 字幕トラック選択ボトムシート。
Future<SubtitleSelection?> showSubtitleTrackSheet({
  required BuildContext context,
  required SubtitleSelection current,
  required bool hasExternal,
  required List<SubtitleTrack> embeddedTracks,
}) {
  return showModalBottomSheet<SubtitleSelection>(
    context: context,
    showDragHandle: true,
    builder: (context) {
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Text(
                '字幕',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            ListTile(
              title: const Text('オフ'),
              leading: Icon(
                current.mode == SubtitleSelectionMode.off
                    ? Icons.radio_button_checked
                    : Icons.radio_button_off,
              ),
              onTap: () => Navigator.pop(
                context,
                const SubtitleSelection(mode: SubtitleSelectionMode.off),
              ),
            ),
            if (hasExternal)
              ListTile(
                title: const Text('外部字幕（.srt / .vtt）'),
                leading: Icon(
                  current.mode == SubtitleSelectionMode.external
                      ? Icons.radio_button_checked
                      : Icons.radio_button_off,
                ),
                onTap: () => Navigator.pop(
                  context,
                  const SubtitleSelection(
                    mode: SubtitleSelectionMode.external,
                  ),
                ),
              ),
            for (final track in embeddedTracks)
              ListTile(
                title: Text(subtitleTrackLabel(track)),
                leading: Icon(
                  current.mode == SubtitleSelectionMode.embedded &&
                          current.embeddedTrack == track
                      ? Icons.radio_button_checked
                      : Icons.radio_button_off,
                ),
                onTap: () => Navigator.pop(
                  context,
                  SubtitleSelection(
                    mode: SubtitleSelectionMode.embedded,
                    embeddedTrack: track,
                  ),
                ),
              ),
          ],
        ),
      );
    },
  );
}
