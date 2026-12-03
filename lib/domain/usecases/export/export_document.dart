import 'package:path/path.dart' as p;

import '../../../core/errors/failures.dart';
import '../../../core/utils/file_utils.dart';
import '../../../core/utils/result.dart';
import '../../entities/export_options.dart';
import '../../entities/scan_page.dart';
import '../../enums/export_format.dart';
import '../../repositories/document_repository.dart';
import '../../services/image_processor.dart';
import '../../services/pdf_service.dart';
import '../../services/storage_service.dart';

/// Builds the export files of a document in the temporary exports folder:
/// one PDF, or one PNG/JPG per page.
class ExportDocument {
  ExportDocument(this._repository, this._storage, this._processor, this._pdf);

  final DocumentRepository _repository;
  final StorageService _storage;
  final ImageProcessor _processor;
  final PdfService _pdf;

  /// Returns the paths of the created files.
  Future<Result<List<String>>> call(String documentId, ExportOptions options) async {
    final loaded = await _repository.getDocument(documentId);
    final document = loaded.valueOrNull;
    if (document == null) return Result.err(loaded.failureOrNull!);

    final range = options.pageRange;
    final pages = <ScanPage>[
      for (var i = 0; i < document.pages.length; i++)
        if (range == null || range.contains(i + 1)) document.pages[i],
    ];
    if (pages.isEmpty) return const Result.err(ValidationFailure('Those pages do not exist in this document.'));

    final dirResult = await _storage.exportsDir();
    final dir = dirResult.valueOrNull;
    if (dir == null) return Result.err(dirResult.failureOrNull!);
    final base = FileUtils.safeName(document.name);

    if (options.format == ExportFormat.pdf) {
      final output = p.join(dir, '$base.pdf');
      final built = await _pdf.buildPdf(
        imagePaths: [for (final page in pages) page.processedPath],
        outputPath: output,
        pageSize: options.pageSize,
        quality: options.quality,
      );
      return built.map((_) => [output]);
    }

    final ext = options.format.name;
    final outputs = <String>[];
    for (var i = 0; i < pages.length; i++) {
      final output = p.join(dir, pages.length == 1 ? '$base.$ext' : '${base}_${i + 1}.$ext');
      final converted = await _processor.convert(
        sourcePath: pages[i].processedPath,
        outputPath: output,
        format: options.format,
        quality: options.quality,
      );
      if (converted.isErr) return Result.err(converted.failureOrNull!);
      outputs.add(output);
    }
    return Result.ok(outputs);
  }
}
