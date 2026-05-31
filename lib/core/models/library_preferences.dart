enum VideoSortField { title, modifiedAt, duration, lastWatched }

enum VideoFilter { all, unwatched, inProgress }

class LibraryPreferences {
  const LibraryPreferences({
    this.sortField = VideoSortField.modifiedAt,
    this.sortAscending = false,
    this.filter = VideoFilter.all,
    this.gridView = false,
    this.searchQuery = '',
  });

  final VideoSortField sortField;
  final bool sortAscending;
  final VideoFilter filter;
  final bool gridView;
  final String searchQuery;

  LibraryPreferences copyWith({
    VideoSortField? sortField,
    bool? sortAscending,
    VideoFilter? filter,
    bool? gridView,
    String? searchQuery,
  }) {
    return LibraryPreferences(
      sortField: sortField ?? this.sortField,
      sortAscending: sortAscending ?? this.sortAscending,
      filter: filter ?? this.filter,
      gridView: gridView ?? this.gridView,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}
