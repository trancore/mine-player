import 'package:media_kit/media_kit.dart';

/// 字幕の選択モード。
enum SubtitleSelectionMode {
  off,
  external,
  embedded,
}

/// 現在の字幕設定。
class SubtitleSelection {
  const SubtitleSelection({
    this.mode = SubtitleSelectionMode.off,
    this.embeddedTrack,
  });

  final SubtitleSelectionMode mode;
  final SubtitleTrack? embeddedTrack;

  SubtitleSelection copyWith({
    SubtitleSelectionMode? mode,
    SubtitleTrack? embeddedTrack,
    bool clearEmbedded = false,
  }) {
    return SubtitleSelection(
      mode: mode ?? this.mode,
      embeddedTrack:
          clearEmbedded ? null : (embeddedTrack ?? this.embeddedTrack),
    );
  }
}

/// media_kit の字幕トラック一覧から選択可能な埋め込みトラックを抽出。
List<SubtitleTrack> selectableEmbeddedSubtitleTracks(List<SubtitleTrack> all) {
  return all
      .where((t) => t.id != 'auto' && t.id != 'no' && !t.uri && !t.data)
      .toList();
}

String subtitleTrackLabel(SubtitleTrack track) {
  final parts = <String>[];
  if (track.title != null && track.title!.isNotEmpty) {
    parts.add(track.title!);
  }
  if (track.language != null && track.language!.isNotEmpty) {
    parts.add(track.language!);
  }
  if (parts.isEmpty) {
    return 'トラック ${track.id}';
  }
  return parts.join(' · ');
}
