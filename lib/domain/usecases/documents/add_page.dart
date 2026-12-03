import '../../../core/utils/result.dart';
import '../../entities/page_draft.dart';
import '../../repositories/document_repository.dart';
import 'build_pages.dart';

/// Adds one or more pages to the end of an existing document.
class AddPage {
  AddPage(this._repository, this._buildPages);

  final DocumentRepository _repository;
  final BuildPages _buildPages;

  Future<Result<void>> call(String documentId, List<PageDraft> pages) async {
    final doc = await _repository.getDocument(documentId);
    if (doc.isErr) return Result.err(doc.failureOrNull!);
    final built = await _buildPages(documentId: documentId, drafts: pages, startIndex: doc.valueOrNull!.pageCount);
    final scanPages = built.valueOrNull;
    if (scanPages == null) return Result.err(built.failureOrNull!);
    return _repository.addPages(documentId, scanPages);
  }
}
