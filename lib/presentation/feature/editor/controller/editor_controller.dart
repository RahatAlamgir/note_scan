import 'dart:ui' show Offset;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../domain/enums/page_filter.dart';

/// Normalised (0..1) crop corners: top-left, top-right, bottom-right, bottom-left.
typedef CropCorners = List<Offset>;

/// UI state of the editor and crop screens (placeholder pages).
class EditorState {
  const EditorState({
    this.pageIndex = 0,
    this.pageCount = 3,
    this.filter = PageFilter.lighten,
    this.quarterTurns = 0,
    this.comparing = false,
    this.corners = EditorController.autoCorners,
  });

  final int pageIndex;
  final int pageCount;
  final PageFilter filter;
  final int quarterTurns;

  /// While true the preview shows the unfiltered page.
  final bool comparing;
  final CropCorners corners;

  EditorState copyWith({
    int? pageIndex,
    int? pageCount,
    PageFilter? filter,
    int? quarterTurns,
    bool? comparing,
    CropCorners? corners,
  }) =>
      EditorState(
        pageIndex: pageIndex ?? this.pageIndex,
        pageCount: pageCount ?? this.pageCount,
        filter: filter ?? this.filter,
        quarterTurns: quarterTurns ?? this.quarterTurns,
        comparing: comparing ?? this.comparing,
        corners: corners ?? this.corners,
      );
}

/// Controls page preview, filters, rotation and crop corners.
class EditorController extends Notifier<EditorState> {
  static const List<Offset> autoCorners = [Offset(0.10, 0.08), Offset(0.90, 0.07), Offset(0.92, 0.92), Offset(0.08, 0.93)];
  static const List<Offset> fullCorners = [Offset(0, 0), Offset(1, 0), Offset(1, 1), Offset(0, 1)];

  @override
  EditorState build() => const EditorState();

  void nextPage() => state = state.copyWith(pageIndex: (state.pageIndex + 1).clamp(0, state.pageCount - 1));

  void previousPage() => state = state.copyWith(pageIndex: (state.pageIndex - 1).clamp(0, state.pageCount - 1));

  void setFilter(PageFilter f) => state = state.copyWith(filter: f);

  void rotate() => state = state.copyWith(quarterTurns: (state.quarterTurns + 1) % 4);

  void setComparing(bool v) => state = state.copyWith(comparing: v);

  void deletePage() {
    final left = state.pageCount - 1;
    state = state.copyWith(pageCount: left < 1 ? 1 : left, pageIndex: state.pageIndex.clamp(0, (left < 1 ? 1 : left) - 1));
  }

  /// Moves one crop corner to a normalised position.
  void moveCorner(int index, Offset normalized) {
    final next = [...state.corners];
    next[index] = Offset(normalized.dx.clamp(0.0, 1.0), normalized.dy.clamp(0.0, 1.0));
    state = state.copyWith(corners: next);
  }

  void autoDetect() => state = state.copyWith(corners: autoCorners);

  void fullPage() => state = state.copyWith(corners: fullCorners);
}

final editorControllerProvider = NotifierProvider.autoDispose<EditorController, EditorState>(EditorController.new);
