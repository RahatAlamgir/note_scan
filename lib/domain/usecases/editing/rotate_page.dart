import '../../../core/utils/result.dart';
import '../../entities/scan_page.dart';
import '../../repositories/document_repository.dart';
import 'reprocess_page.dart';

/// Rotates a page by 90 degrees clockwise.
class RotatePage {
  RotatePage(this._repository, this._reprocess);

  final DocumentRepository _repository;
  final ReprocessPage _reprocess;

  Future<Result<ScanPage>> call(String pageId) async {
    final loaded = await _repository.getPage(pageId);
    final page = loaded.valueOrNull;
    if (page == null) return Result.err(loaded.failureOrNull!);
    // The crop is kept on the page the user sees, so it turns with the page.
    return _reprocess(page.copyWith(rotation: (page.rotation + 90) % 360, crop: page.crop.rotatedClockwise()));
  }
}
