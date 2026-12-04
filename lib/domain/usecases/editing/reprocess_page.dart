import '../../../core/utils/result.dart';
import '../../entities/scan_page.dart';
import '../../repositories/document_repository.dart';
import '../../services/image_processor.dart';

/// Rebuilds the edited image and thumbnail of a page from its edit parameters
/// and saves the page. Shared by the editing use cases.
class ReprocessPage {
  ReprocessPage(this._repository, this._processor);

  final DocumentRepository _repository;
  final ImageProcessor _processor;

  Future<Result<ScanPage>> call(ScanPage page) async {
    final processed = await _processor.process(
      originalPath: page.originalPath,
      outputPath: page.processedPath,
      filter: page.filter,
      filterAmount: page.filterAmount,
      rotation: page.rotation,
      crop: page.crop,
    );
    if (processed.isErr) return Result.err(processed.failureOrNull!);

    final thumb = await _processor.createThumbnail(sourcePath: page.processedPath, outputPath: page.thumbnailPath);
    if (thumb.isErr) return Result.err(thumb.failureOrNull!);

    final saved = await _repository.updatePage(page);
    return saved.map((_) => page);
  }
}
