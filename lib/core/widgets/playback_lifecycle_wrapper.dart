import 'dart:async';

import 'package:flutter/material.dart';

import '../../features/player/services/player_audio_service.dart';

/// アプリ終了時にメディア通知のコントロールを無効化する。
class PlaybackLifecycleWrapper extends StatefulWidget {
  const PlaybackLifecycleWrapper({required this.child, super.key});

  final Widget child;

  @override
  State<PlaybackLifecycleWrapper> createState() =>
      _PlaybackLifecycleWrapperState();
}

class _PlaybackLifecycleWrapperState extends State<PlaybackLifecycleWrapper>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.detached) {
      unawaited(PlayerAudioService.stopPlayback());
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
