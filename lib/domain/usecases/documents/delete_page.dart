import '../../../core/utils/result.dart';
import '../../repositories/document_repository.dart';

/// Deletes one page of a document.
class DeletePage {
  DeletePage(this._repository);

  final DocumentRepository _repository;

  Future<Result<void>> call(String pageId) => _repository.deletePage(pageId);
}
