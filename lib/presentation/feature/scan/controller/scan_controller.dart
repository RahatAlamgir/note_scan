import 'package:flutter_riverpod/flutter_riverpod.dart';

/// UI state of the scan screen (placeholder: no real camera yet).
class ScanState {
  const ScanState({this.permissionGranted = false, this.pageCount = 1});

  final bool permissionGranted;

  /// Pages captured so far in this session.
  final int pageCount;

  ScanState copyWith({bool? permissionGranted, int? pageCount}) =>
      ScanState(permissionGranted: permissionGranted ?? this.permissionGranted, pageCount: pageCount ?? this.pageCount);
}

/// Controls the scan screen. Real permission + scanner come in Phase 5.
class ScanController extends Notifier<ScanState> {
  @override
  ScanState build() => const ScanState();

  void grantPermission() => state = state.copyWith(permissionGranted: true);

  void capture() => state = state.copyWith(pageCount: state.pageCount + 1);

  void undo() => state = state.copyWith(pageCount: state.pageCount > 0 ? state.pageCount - 1 : 0);
}

final scanControllerProvider = NotifierProvider.autoDispose<ScanController, ScanState>(ScanController.new);
