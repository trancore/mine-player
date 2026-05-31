import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/library_preferences.dart';

final libraryPreferencesProvider =
    NotifierProvider<LibraryPreferencesNotifier, LibraryPreferences>(
  LibraryPreferencesNotifier.new,
);

class LibraryPreferencesNotifier extends Notifier<LibraryPreferences> {
  @override
  LibraryPreferences build() => const LibraryPreferences();

  void setSearch(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void setSort(VideoSortField field, {bool? ascending}) {
    final sameField = state.sortField == field;
    state = state.copyWith(
      sortField: field,
      sortAscending: ascending ?? (sameField ? !state.sortAscending : false),
    );
  }

  void setFilter(VideoFilter filter) {
    state = state.copyWith(filter: filter);
  }

  void toggleGridView() {
    state = state.copyWith(gridView: !state.gridView);
  }
}
