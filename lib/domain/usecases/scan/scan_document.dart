import '../../../core/utils/result.dart';
import '../../entities/page_draft.dart';
import '../../services/scanner_service.dart';

/// Opens the scanner and returns the scanned pages as drafts.
class ScanDocument {
  ScanDocument(this._scanner);

  final ScannerService _scanner;

  /// Empty list when the user cancelled.
  Future<Result<List<PageDraft>>> call() async {
    final result = await _scanner.scan();
    return result.map((paths) => [for (final p in paths) PageDraft(sourcePath: p)]);
  }
}
