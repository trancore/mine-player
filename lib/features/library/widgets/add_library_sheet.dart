import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/repositories/manual_video_repository.dart';
import '../../../core/utils/file_format.dart';
import '../../settings/providers/custom_directories_provider.dart';
import '../../../core/providers/video_list_provider.dart';

/// ライブラリへの動画ファイル / フォルダ追加。
Future<void> showAddLibrarySheet(BuildContext context, WidgetRef ref) async {
  final action = await showModalBottomSheet<_AddLibraryAction>(
    context: context,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.video_file_outlined),
            title: const Text('動画ファイルを追加'),
            onTap: () => Navigator.pop(context, _AddLibraryAction.files),
          ),
          ListTile(
            leading: const Icon(Icons.create_new_folder_outlined),
            title: const Text('フォルダを追加'),
            subtitle: const Text('フォルダ内の動画を再帰的にスキャン'),
            onTap: () => Navigator.pop(context, _AddLibraryAction.directory),
          ),
        ],
      ),
    ),
  );

  if (!context.mounted || action == null) {
    return;
  }

  switch (action) {
    case _AddLibraryAction.files:
      await _addVideoFiles(context, ref);
    case _AddLibraryAction.directory:
      await _addVideoDirectory(context, ref);
  }
}

enum _AddLibraryAction { files, directory }

Future<void> _addVideoFiles(BuildContext context, WidgetRef ref) async {
  final result = await FilePicker.platform.pickFiles(
    type: FileType.video,
    allowMultiple: true,
  );
  if (result == null || result.files.isEmpty) {
    return;
  }
  final paths = result.files
      .map((f) => f.path)
      .whereType<String>()
      .where(isVideoFilePath)
      .toList();
  if (paths.isEmpty) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('対応している動画形式のファイルを選択してください')),
      );
    }
    return;
  }
  await ref.read(manualVideoRepositoryProvider).addPaths(paths);
  await ref.read(videoListProvider.notifier).refresh();
  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${paths.length} 件の動画を追加しました')),
    );
  }
}

Future<void> _addVideoDirectory(BuildContext context, WidgetRef ref) async {
  await pickAndAddCustomDirectory(
    context,
    ref,
    successMessage: 'フォルダを登録し、動画をスキャンしました',
  );
}
