import '../../../core/utils/result.dart';
import '../../entities/scan_page.dart';
import '../../enums/page_filter.dart';
import '../../repositories/document_repository.dart';
import 'reprocess_page.dart';

/// Changes the filter of a page (the original image is kept).
class ApplyFilter {
  ApplyFilter(this._repository, this._reprocess);

  final DocumentRepository _repository;
  final ReprocessPage _reprocess;

  Future<Result<ScanPage>> call(String pageId, PageFilter filter, {int amount = defaultFilterAmount}) async {
    final loaded = await _repository.getPage(pageId);
    final page = loaded.valueOrNull;
    if (page == null) return Result.err(loaded.failureOrNull!);
    return _reprocess(page.copyWith(filter: filter, filterAmount: amount));
  }
}
