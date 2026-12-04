import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/data_providers.dart';
import '../../../../domain/entities/document.dart';
import '../../../../domain/enums/sort_option.dart';
import '../../settings/controller/settings_controller.dart';

/// Immutable UI state of the Files tab.
class FilesState {
  const FilesState({
    this.gridView = false,
    this.selectMode = false,
    this.searching = false,
    this.query = '',
    this.sort = SortOption.newestFirst,
    this.selectedIds = const {},
    this.folderId,
  });

  final bool gridView;
  final bool selectMode;
  final bool searching;
  final String query;
  final SortOption sort;
  final Set<String> selectedIds;

  /// Folder the list is limited to (null = all documents).
  final String? folderId;

  FilesState copyWith({
    bool? gridView,
    bool? selectMode,
    bool? searching,
    String? query,
    SortOption? sort,
    Set<String>? selectedIds,
    String? folderId,
    bool clearFolder = false,
  }) =>
      FilesState(
        gridView: gridView ?? this.gridView,
        selectMode: selectMode ?? this.selectMode,
        searching: searching ?? this.searching,
        query: query ?? this.query,
        sort: sort ?? this.sort,
        selectedIds: selectedIds ?? this.selectedIds,
        folderId: clearFolder ? null : (folderId ?? this.folderId),
      );
}

/// Holds Files tab state: view mode, sort, search, folder filter and
/// multi-select. Sort and view mode are saved in the settings.
class FilesController extends Notifier<FilesState> {
  @override
  FilesState build() {
    final saved = ref.read(currentSettingsProvider);
    // Settings load a moment after start-up: adopt them when they arrive.
    ref.listen(currentSettingsProvider, (_, next) {
      if (next.sort != state.sort || next.gridView != state.gridView) {
        state = state.copyWith(sort: next.sort, gridView: next.gridView);
      }
    });
    return FilesState(sort: saved.sort, gridView: saved.gridView);
  }

  void toggleGrid() {
    final grid = !state.gridView;
    state = state.copyWith(gridView: grid);
    ref.read(settingsActionsProvider).setGridView(grid);
  }

  void setSort(SortOption sort) {
    state = state.copyWith(sort: sort);
    ref.read(settingsActionsProvider).setSort(sort);
  }

  void setQuery(String q) => state = state.copyWith(query: q);

  void startSearch() => state = state.copyWith(searching: true);

  void stopSearch() => state = state.copyWith(searching: false, query: '');

  /// Tapping the open folder again shows all documents.
  void toggleFolder(String id) => state = state.folderId == id ? state.copyWith(clearFolder: true) : state.copyWith(folderId: id);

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

/// Documents after search, sort and folder filter (live from the database).
final visibleDocumentsProvider = StreamProvider.autoDispose<List<Document>>((ref) {
  final query = ref.watch(filesControllerProvider.select((s) => s.query.trim()));
  final sort = ref.watch(filesControllerProvider.select((s) => s.sort));
  final folderId = ref.watch(filesControllerProvider.select((s) => s.folderId));
  return ref.watch(documentRepositoryProvider).watchDocuments(query: query, sort: sort, folderId: folderId);
});
