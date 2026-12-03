import 'package:flutter_riverpod/flutter_riverpod.dart';

/// UI state of the PDF viewer (placeholder pages).
class ViewerState {
  const ViewerState({this.pageIndex = 0, this.pageCount = 3});

  final int pageIndex;
  final int pageCount;

  ViewerState copyWith({int? pageIndex}) => ViewerState(pageIndex: pageIndex ?? this.pageIndex, pageCount: pageCount);
}

/// Tracks the visible page of the viewer.
class ViewerController extends Notifier<ViewerState> {
  @override
  ViewerState build() => const ViewerState();

  void setPage(int i) => state = state.copyWith(pageIndex: i);
}

final viewerControllerProvider = NotifierProvider.autoDispose<ViewerController, ViewerState>(ViewerController.new);
