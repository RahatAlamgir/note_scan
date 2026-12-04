import 'package:path/path.dart' as p;

import '../../../core/utils/result.dart';
import '../../entities/page_draft.dart';
import '../../services/docx_pages_service.dart';
import '../../services/import_service.dart';
import '../../services/pdf_pages_service.dart';
import '../../services/storage_service.dart';

/// Pages of an imported file.
class ImportedFile {
  const ImportedFile(this.pages, {this.name, this.openAsReader = false});

  /// One draft per page; empty when the user cancelled.
  final List<PageDraft> pages;

  /// Name for the document (the file name without extension).
  final String? name;

  /// Word files are saved and opened for reading, not sent to the editor.
  final bool openAsReader;
}

/// Lets the user pick a PDF or Word file and turns its pages into drafts
/// (one image per page).
class ImportFile {
  ImportFile(this._import, this._pdf, this._docx, this._storage);

  final ImportService _import;
  final PdfPagesService _pdf;
  final DocxPagesService _docx;
  final StorageService _storage;

  Future<Result<ImportedFile>> call() async {
    final picked = await _import.pickDocument();
    final path = picked.valueOrNull;
    if (path == null) {
      final failure = picked.failureOrNull;
      return failure == null ? const Result.ok(ImportedFile([])) : Result.err(failure);
    }
    final dir = await _storage.exportsDir();
    final outputDir = dir.valueOrNull;
    if (outputDir == null) return Result.err(dir.failureOrNull!);
    final isWord = path.toLowerCase().endsWith('.docx');
    final rendered = isWord
        ? await _docx.renderPages(docxPath: path, outputDir: outputDir)
        : await _pdf.renderPages(pdfPath: path, outputDir: outputDir);
    return rendered.map(
      (paths) => ImportedFile(
        [for (final f in paths) PageDraft(sourcePath: f)],
        name: isWord ? p.basenameWithoutExtension(path) : null,
        openAsReader: isWord,
      ),
    );
  }
}
