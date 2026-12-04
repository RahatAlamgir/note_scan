import 'package:path/path.dart' as p;

import '../../../core/utils/cancel_token.dart';
import '../../../core/utils/result.dart';
import '../../entities/page_draft.dart';
import '../../services/docx_pages_service.dart';
import '../../services/import_service.dart';
import '../../services/pdf_pages_service.dart';
import '../../services/pptx_pages_service.dart';
import '../../services/storage_service.dart';

/// Pages of an imported file.
class ImportedFile {
  const ImportedFile(this.pages, {this.name, this.openAsReader = false});

  /// One draft per page; empty when the user cancelled.
  final List<PageDraft> pages;

  /// Name for the document (the file name without extension).
  final String? name;

  /// Word and PowerPoint files are saved and opened for reading, not sent to the editor.
  final bool openAsReader;
}

/// Lets the user pick a PDF, Word or PowerPoint file and turns its pages into drafts
/// (one image per page).
class ImportFile {
  ImportFile(this._import, this._pdf, this._docx, this._pptx, this._storage);

  final ImportService _import;
  final PdfPagesService _pdf;
  final DocxPagesService _docx;
  final PptxPagesService _pptx;
  final StorageService _storage;

  /// Lets the user pick a file; null when they cancelled.
  Future<Result<String?>> pick() => _import.pickDocument();

  /// Draws the pages of the PDF or Word file at [path] (used by "Open with" too).
  Future<Result<ImportedFile>> fromPath(
    String path, {
    CancelToken? cancel,
  }) async {
    final dir = await _storage.exportsDir();
    final outputDir = dir.valueOrNull;
    if (outputDir == null) return Result.err(dir.failureOrNull!);
    final lower = path.toLowerCase();
    final isWord = lower.endsWith('.docx');
    final isSlides = lower.endsWith('.pptx');
    final rendered = isWord
        ? await _docx.renderPages(docxPath: path, outputDir: outputDir, cancel: cancel)
        : isSlides
            ? await _pptx.renderPages(pptxPath: path, outputDir: outputDir, cancel: cancel)
            : await _pdf.renderPages(pdfPath: path, outputDir: outputDir, cancel: cancel);
    final reader = isWord || isSlides;
    return rendered.map(
      (paths) => ImportedFile(
        [for (final f in paths) PageDraft(sourcePath: f)],
        name: reader ? p.basenameWithoutExtension(path) : null,
        openAsReader: reader,
      ),
    );
  }
}
