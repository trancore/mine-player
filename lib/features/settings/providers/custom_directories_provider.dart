import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/video_list_provider.dart';
import '../../../core/repositories/custom_directory_repository.dart';

final customDirectoriesProvider = FutureProvider<List<String>>((ref) async {
  return ref.read(customDirectoryRepositoryProvider).getPaths();
});

Future<void> addCustomDirectory(WidgetRef ref, String path) async {
  await ref.read(customDirectoryRepositoryProvider).addDirectory(path);
  ref.invalidate(customDirectoriesProvider);
  await ref.read(videoListProvider.notifier).refresh();
}

Future<void> removeCustomDirectory(WidgetRef ref, String path) async {
  await ref.read(customDirectoryRepositoryProvider).removeDirectory(path);
  ref.invalidate(customDirectoriesProvider);
  await ref.read(videoListProvider.notifier).refresh();
}

/// ディレクトリピッカーでフォルダを選び、ライブラリに登録する。
Future<void> pickAndAddCustomDirectory(
  BuildContext context,
  WidgetRef ref, {
  required String successMessage,
}) async {
  final path = await FilePicker.platform.getDirectoryPath();
  if (path == null) {
    return;
  }
  await addCustomDirectory(ref, path);
  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(successMessage)),
    );
  }
}
