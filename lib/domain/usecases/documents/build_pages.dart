import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

import '../../../core/errors/failures.dart';
import '../../../core/utils/file_utils.dart';
import '../../../core/utils/result.dart';
import '../../entities/page_draft.dart';
import '../../entities/scan_page.dart';
import '../../services/image_processor.dart';
import '../../services/storage_service.dart';

/// Turns page drafts into saved page files: copies the original into the
/// document folder, creates the edited image and the thumbnail.
/// Shared by `SaveDocument` and `AddPage`.
class BuildPages {
  BuildPages(this._storage, this._processor, {String Function()? newId}) : _newId = newId ?? (() => const Uuid().v4());

  final StorageService _storage;
  final ImageProcessor _processor;
  final String Function() _newId;

  /// Pages get indexes starting at [startIndex]. If one page fails, the files
  /// made so far are removed and the failure is returned.
  Future<Result<List<ScanPage>>> call({
    required String documentId,
    required List<PageDraft> drafts,
    int startIndex = 0,
  }) async {
    if (drafts.isEmpty) return const Result.err(ValidationFailure('There are no pages to save.'));
    final dirResult = await _storage.documentDir(documentId);
    final dir = dirResult.valueOrNull;
    if (dir == null) return Result.err(dirResult.failureOrNull!);

    final pages = <ScanPage>[];
    for (var i = 0; i < drafts.length; i++) {
      final result = await _buildOne(dir, documentId, startIndex + i, drafts[i]);
      final page = result.valueOrNull;
      if (page == null) {
        await _cleanUp(pages);
        return Result.err(result.failureOrNull!);
      }
      pages.add(page);
    }
    return Result.ok(pages);
  }

  Future<Result<ScanPage>> _buildOne(String dir, String documentId, int index, PageDraft draft) async {
    final id = _newId();
    final ext = FileUtils.extensionOf(draft.sourcePath);
    final page = ScanPage(
      id: id,
      documentId: documentId,
      index: index,
      originalPath: p.join(dir, 'original_$id.${ext.isEmpty ? 'jpg' : ext}'),
      processedPath: p.join(dir, 'processed_$id.jpg'),
      thumbnailPath: p.join(dir, 'thumb_$id.jpg'),
      filter: draft.filter,
      filterAmount: draft.filterAmount,
      rotation: draft.rotation,
      crop: draft.crop,
    );

    final copied = await _storage.copyFile(draft.sourcePath, page.originalPath);
    if (copied.isErr) return Result.err(copied.failureOrNull!);

    final processed = await _processor.process(
      originalPath: page.originalPath,
      outputPath: page.processedPath,
      filter: page.filter,
      filterAmount: page.filterAmount,
      rotation: page.rotation,
      crop: page.crop,
    );
    if (processed.isErr) {
      await _cleanUp([page]);
      return Result.err(processed.failureOrNull!);
    }

    final thumb = await _processor.createThumbnail(sourcePath: page.processedPath, outputPath: page.thumbnailPath);
    if (thumb.isErr) {
      await _cleanUp([page]);
      return Result.err(thumb.failureOrNull!);
    }
    return Result.ok(page);
  }

  Future<void> _cleanUp(List<ScanPage> pages) async {
    for (final page in pages) {
      for (final path in [page.originalPath, page.processedPath, page.thumbnailPath]) {
        await _storage.deleteFile(path);
      }
    }
  }
}
