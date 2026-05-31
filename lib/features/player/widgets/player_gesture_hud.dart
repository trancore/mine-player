import 'package:flutter/material.dart';

import '../../../core/utils/duration_format.dart';

/// 音量・輝度変更時の中央 HUD。
class PlayerGestureHud extends StatelessWidget {
  const PlayerGestureHud({
    required this.icon,
    required this.percent,
    super.key,
  });

  final IconData icon;
  final int percent;

  @override
  Widget build(BuildContext context) {
    final level = percent.clamp(0, 100);
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.black54,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 36),
            const SizedBox(height: 8),
            Text(
              '$level%',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

IconData volumeHudIcon(int percent) {
  if (percent == 0) {
    return Icons.volume_off;
  }
  if (percent < 50) {
    return Icons.volume_down;
  }
  return Icons.volume_up;
}

IconData brightnessHudIcon(int percent) {
  if (percent < 25) {
    return Icons.brightness_low;
  }
  if (percent < 75) {
    return Icons.brightness_medium;
  }
  return Icons.brightness_high;
}

/// 左右スワイプでのシーク時の中央 HUD。
class PlayerSeekHud extends StatelessWidget {
  const PlayerSeekHud({
    required this.delta,
    required this.previewPosition,
    super.key,
  });

  final Duration delta;
  final Duration previewPosition;

  @override
  Widget build(BuildContext context) {
    final forward = delta >= Duration.zero;
    final sign = forward ? '+' : '-';
    final label = '$sign${formatDuration(delta.abs())}';

    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.black54,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              forward ? Icons.fast_forward : Icons.fast_rewind,
              color: Colors.white,
              size: 36,
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              formatDuration(previewPosition),
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}
