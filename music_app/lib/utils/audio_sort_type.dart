enum AudioSortType {
  titleAsc,
  titleDesc,
  artistAsc,
  dateAddedDesc,
  durationDesc,
  durationAsc,
}

extension AudioSortTypeExtension on AudioSortType {
  String get displayName {
    switch (this) {
      case AudioSortType.titleAsc:
        return 'Title (A-Z)';
      case AudioSortType.titleDesc:
        return 'Title (Z-A)';
      case AudioSortType.artistAsc:
        return 'Artist (A-Z)';
      case AudioSortType.dateAddedDesc:
        return 'Recently Added';
      case AudioSortType.durationDesc:
        return 'Duration (Longest)';
      case AudioSortType.durationAsc:
        return 'Duration (Shortest)';
    }
  }
}
