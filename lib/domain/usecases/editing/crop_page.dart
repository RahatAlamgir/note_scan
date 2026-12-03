import '../../../core/utils/result.dart';
import '../../entities/crop_quad.dart';
import '../../entities/scan_page.dart';
import '../../repositories/document_repository.dart';
import 'reprocess_page.dart';

/// Changes the crop corners of a page (the original image is kept).
class CropPage {
  CropPage(this._repository, this._reprocess);

  final DocumentRepository _repository;
  final ReprocessPage _reprocess;

  Future<Result<ScanPage>> call(String pageId, CropQuad crop) async {
    final loaded = await _repository.getPage(pageId);
    final page = loaded.valueOrNull;
    if (page == null) return Result.err(loaded.failureOrNull!);
    return _reprocess(page.copyWith(crop: crop));
  }
}
