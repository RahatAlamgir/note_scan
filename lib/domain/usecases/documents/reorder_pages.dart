import '../../../core/errors/failures.dart';
import '../../../core/utils/result.dart';
import '../../repositories/document_repository.dart';

/// Changes the order of the pages of a document.
class ReorderPages {
  ReorderPages(this._repository);

  final DocumentRepository _repository;

  /// [orderedPageIds] must contain every page of the document exactly once.
  Future<Result<void>> call(String documentId, List<String> orderedPageIds) async {
    final doc = await _repository.getDocument(documentId);
    final document = doc.valueOrNull;
    if (document == null) return Result.err(doc.failureOrNull!);
    final existing = document.pages.map((p) => p.id).toSet();
    if (orderedPageIds.length != existing.length || !existing.containsAll(orderedPageIds)) {
      return const Result.err(ValidationFailure('The page list does not match the document.'));
    }
    return _repository.reorderPages(documentId, orderedPageIds);
  }
}
