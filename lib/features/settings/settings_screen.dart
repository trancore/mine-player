import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../core/constants/playback_rates.dart';
import 'app_settings_provider.dart';
import 'player_settings_provider.dart';
import 'providers/custom_directories_provider.dart';

/// アプリ設定。
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playerSettings = ref.watch(playerSettingsProvider);
    final appSettings = ref.watch(appSettingsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('設定')),
      body: ListView(
        children: [
          const ListTile(
            title: Text('外観'),
            subtitle: Text('テーマ'),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SegmentedButton<ThemeMode>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(
                  value: ThemeMode.system,
                  label: Text('システム'),
                  icon: Icon(Icons.brightness_auto),
                ),
                ButtonSegment(
                  value: ThemeMode.light,
                  label: Text('ライト'),
                  icon: Icon(Icons.light_mode),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  label: Text('ダーク'),
                  icon: Icon(Icons.dark_mode),
                ),
              ],
              selected: {appSettings.themeMode},
              onSelectionChanged: (values) {
                ref
                    .read(appSettingsProvider.notifier)
                    .setThemeMode(values.first);
              },
            ),
          ),
          const Divider(),
          const ListTile(
            title: Text('再生'),
            subtitle: Text('デフォルトの再生速度'),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SegmentedButton<double>(
                showSelectedIcon: false,
                style: SegmentedButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                ),
                segments: [
                  for (final rate in kPlaybackRates)
                    ButtonSegment(
                      value: rate,
                      label: Text('${rate}x', softWrap: false),
                    ),
                ],
                selected: {playerSettings.defaultPlaybackRate},
                onSelectionChanged: (values) {
                  ref
                      .read(playerSettingsProvider.notifier)
                      .setDefaultPlaybackRate(values.first);
                },
              ),
            ),
          ),
          const Divider(),
          const ListTile(
            title: Text('ライブラリ'),
            subtitle: Text('スキャンする動画フォルダ'),
          ),
          const _CustomDirectoriesSection(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: OutlinedButton.icon(
              onPressed: () => pickAndAddCustomDirectory(
                context,
                ref,
                successMessage: 'フォルダを登録しました',
              ),
              icon: const Icon(Icons.create_new_folder_outlined),
              label: const Text('フォルダを追加'),
            ),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.folder_open),
            title: const Text('ストレージ権限'),
            subtitle: const Text('動画へのアクセス許可を確認・変更'),
            onTap: openAppSettings,
          ),
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('MinePlayer'),
            subtitle: Text('Phase 3 — 埋め込み字幕・PiP・バックグラウンド再生'),
          ),
        ],
      ),
    );
  }
}

class _CustomDirectoriesSection extends ConsumerWidget {
  const _CustomDirectoriesSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final directories = ref.watch(customDirectoriesProvider);

    return directories.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (_, _) => const Padding(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Text('フォルダ一覧の読み込みに失敗しました'),
      ),
      data: (paths) {
        if (paths.isEmpty) {
          return const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              '登録フォルダはありません。Downloads など任意のローカルフォルダを追加できます。',
              style: TextStyle(color: Colors.grey),
            ),
          );
        }
        return Column(
          children: [
            for (final path in paths)
              ListTile(
                dense: true,
                leading: const Icon(Icons.folder_outlined),
                title: Text(
                  path,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: IconButton(
                  tooltip: '削除',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () async {
                    await removeCustomDirectory(ref, path);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('フォルダを削除しました')),
                      );
                    }
                  },
                ),
              ),
          ],
        );
      },
    );
  }
}
