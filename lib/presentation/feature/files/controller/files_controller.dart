import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../domain/enums/sort_option.dart';
import '../../../core/placeholder/placeholder_document.dart';
import '../../../core/placeholder/placeholder_providers.dart';

/// Immutable UI state of the Files tab.
class FilesState {
  const FilesState({
    this.gridView = false,
    this.selectMode = false,
    this.searching = false,
    this.query = '',
    this.sort = SortOption.newestFirst,
    this.selectedIds = const {},
  });

  final bool gridView;
  final bool selectMode;
  final bool searching;
  final String query;
  final SortOption sort;
  final Set<String> selectedIds;

  FilesState copyWith({
    bool? gridView,
    bool? selectMode,
    bool? searching,
    String? query,
    SortOption? sort,
    Set<String>? selectedIds,
  }) =>
      FilesState(
        gridView: gridView ?? this.gridView,
        selectMode: selectMode ?? this.selectMode,
        searching: searching ?? this.searching,
        query: query ?? this.query,
        sort: sort ?? this.sort,
        selectedIds: selectedIds ?? this.selectedIds,
      );
}

/// Holds Files tab state: view mode, sort, search and multi-select.
class FilesController extends Notifier<FilesState> {
  @override
  FilesState build() => const FilesState();

  void toggleGrid() => state = state.copyWith(gridView: !state.gridView);

  void setSort(SortOption sort) => state = state.copyWith(sort: sort);

  void setQuery(String q) => state = state.copyWith(query: q);

  void startSearch() => state = state.copyWith(searching: true);

  void stopSearch() => state = state.copyWith(searching: false, query: '');

  void startSelect([String? firstId]) =>
      state = state.copyWith(selectMode: true, selectedIds: firstId == null ? <String>{} : {firstId});

  void cancelSelect() => state = state.copyWith(selectMode: false, selectedIds: <String>{});

  void toggleSelected(String id) {
    final next = {...state.selectedIds};
    next.contains(id) ? next.remove(id) : next.add(id);
    state = state.copyWith(selectedIds: next);
  }
}

final filesControllerProvider = NotifierProvider<FilesController, FilesState>(FilesController.new);

/// Placeholder documents after search filter and sort.
final visibleDocumentsProvider = Provider<List<PlaceholderDocument>>((ref) {
  final s = ref.watch(filesControllerProvider);
  var docs = [...ref.watch(placeholderDocumentsProvider)];
  final q = s.query.trim().toLowerCase();
  if (q.isNotEmpty) docs = docs.where((d) => d.name.toLowerCase().contains(q)).toList();
  switch (s.sort) {
    case SortOption.newestFirst:
      break; // samples are already newest first
    case SortOption.oldestFirst:
      docs = docs.reversed.toList();
    case SortOption.nameAz:
      docs.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    case SortOption.pageCount:
      docs.sort((a, b) => b.pageCount.compareTo(a.pageCount));
  }
  return docs;
});
