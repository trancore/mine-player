import 'dart:async';

import 'package:media_kit/media_kit.dart';

import '../../../core/models/subtitle_selection.dart';
import '../../../core/services/subtitle_service.dart';

/// 字幕の検出・選択・適用を担当する。
class PlayerSubtitleController {
  PlayerSubtitleController({required this.player});

  final Player player;

  String? subtitlePath;
  List<SubtitleTrack> embeddedTracks = const [];
  SubtitleSelection selection =
      const SubtitleSelection(mode: SubtitleSelectionMode.off);

  StreamSubscription<Tracks>? _tracksSub;

  bool get hasOptions => subtitlePath != null || embeddedTracks.isNotEmpty;

  bool get isActive => selection.mode != SubtitleSelectionMode.off;

  Future<void> prepareForVideo(String filePath) async {
    subtitlePath = await SubtitleService.findSiblingSubtitle(filePath);
    embeddedTracks = const [];
    selection = const SubtitleSelection(mode: SubtitleSelectionMode.off);
  }

  void listenEmbeddedTracks(void Function(List<SubtitleTrack>) onChanged) {
    unawaited(_tracksSub?.cancel());
    _tracksSub = player.stream.tracks.listen((tracks) {
      embeddedTracks = selectableEmbeddedSubtitleTracks(tracks.subtitle);
      onChanged(embeddedTracks);
    });
  }

  SubtitleSelection defaultSelection() {
    final embedded = selectableEmbeddedSubtitleTracks(
      player.state.tracks.subtitle,
    );
    if (subtitlePath != null) {
      return const SubtitleSelection(mode: SubtitleSelectionMode.external);
    }
    if (embedded.isNotEmpty) {
      return SubtitleSelection(
        mode: SubtitleSelectionMode.embedded,
        embeddedTrack: embedded.first,
      );
    }
    return const SubtitleSelection(mode: SubtitleSelectionMode.off);
  }

  Future<void> apply() async {
    switch (selection.mode) {
      case SubtitleSelectionMode.off:
        await player.setSubtitleTrack(SubtitleTrack.no());
      case SubtitleSelectionMode.external:
        if (subtitlePath != null) {
          await player.setSubtitleTrack(
            SubtitleTrack.uri(
              SubtitleService.toFileUri(subtitlePath!),
              title: '外部字幕',
              language: 'und',
            ),
          );
        } else {
          await player.setSubtitleTrack(SubtitleTrack.no());
        }
      case SubtitleSelectionMode.embedded:
        final track = selection.embeddedTrack;
        if (track != null) {
          await player.setSubtitleTrack(track);
        } else {
          await player.setSubtitleTrack(SubtitleTrack.no());
        }
    }
  }

  void dispose() {
    unawaited(_tracksSub?.cancel());
  }
}
