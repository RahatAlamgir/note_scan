import '../../../core/utils/result.dart';
import '../../entities/page_draft.dart';
import '../../services/import_service.dart';
import '../../services/pdf_pages_service.dart';
import '../../services/storage_service.dart';

/// Lets the user pick a PDF and turns its pages into drafts (one image per page).
class ImportPdf {
  ImportPdf(this._import, this._pages, this._storage);

  final ImportService _import;
  final PdfPagesService _pages;
  final StorageService _storage;

  /// Empty list when the user cancelled.
  Future<Result<List<PageDraft>>> call() async {
    final picked = await _import.pickPdf();
    final path = picked.valueOrNull;
    if (path == null) {
      final failure = picked.failureOrNull;
      return failure == null ? const Result.ok([]) : Result.err(failure);
    }
    final dir = await _storage.exportsDir();
    final outputDir = dir.valueOrNull;
    if (outputDir == null) return Result.err(dir.failureOrNull!);
    final rendered = await _pages.renderPages(pdfPath: path, outputDir: outputDir);
    return rendered.map((paths) => [for (final p in paths) PageDraft(sourcePath: p)]);
  }
}
