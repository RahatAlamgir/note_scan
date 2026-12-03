import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/usecase_providers.dart';
import '../../../../core/errors/failures.dart';
import '../../../../domain/entities/page_draft.dart';

/// UI state of the scan screen.
class ScanState {
  const ScanState({this.busy = false, this.failure});

  /// True while the scanner screen is open.
  final bool busy;

  /// Last problem (permission denied, scanner not available...).
  final Failure? failure;
}

/// Opens the document scanner and hands the scanned pages back.
class ScanController extends Notifier<ScanState> {
  @override
  ScanState build() => const ScanState();

  /// Runs the scanner. Returns the drafts (empty if cancelled), or null on failure.
  Future<List<PageDraft>?> scan() async {
    state = const ScanState(busy: true);
    final result = await ref.read(scanDocumentProvider)();
    state = ScanState(failure: result.failureOrNull);
    return result.valueOrNull;
  }
}

final scanControllerProvider = NotifierProvider.autoDispose<ScanController, ScanState>(ScanController.new);
