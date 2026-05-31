import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/models/player_launch_args.dart';
import '../core/models/video_item.dart';
import '../features/library/library_screen.dart';
import '../features/player/player_screen.dart';
import '../features/playlist/playlist_detail_screen.dart';
import '../features/playlist/playlists_screen.dart';
import '../features/settings/settings_screen.dart';
import '../shell/main_shell.dart';

abstract final class AppRoutes {
  static const library = '/';
  static const playlists = '/playlists';
  static const settings = '/settings';
  static const player = '/player';
  static const playlistDetail = '/playlists/detail';
}

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppRoutes.library,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.library,
                builder: (context, state) => const LibraryScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.playlists,
                builder: (context, state) => const PlaylistsScreen(),
                routes: [
                  GoRoute(
                    path: 'detail',
                    builder: (context, state) {
                      final id = state.extra as String?;
                      if (id == null) {
                        return const Scaffold(
                          body: Center(child: Text('プレイリストがありません')),
                        );
                      }
                      return PlaylistDetailScreen(playlistId: id);
                    },
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.settings,
                builder: (context, state) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.player,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final extra = state.extra;
          PlayerLaunchArgs? args;
          if (extra is PlayerLaunchArgs) {
            args = extra;
          } else if (extra is VideoItem) {
            args = PlayerLaunchArgs(queue: [extra]);
          }
          if (args == null || args.queue.isEmpty) {
            return const Scaffold(
              body: Center(child: Text('動画情報がありません')),
            );
          }
          return PlayerScreen(args: args);
        },
      ),
    ],
  );
});
