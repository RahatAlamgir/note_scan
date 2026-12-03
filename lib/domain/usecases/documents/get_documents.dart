import '../../entities/document.dart';
import '../../enums/sort_option.dart';
import '../../repositories/document_repository.dart';

/// Live list of documents (all, or one folder).
class GetDocuments {
  GetDocuments(this._repository);

  final DocumentRepository _repository;

  Stream<List<Document>> call({SortOption sort = SortOption.newestFirst, String? folderId}) {
    return _repository.watchDocuments(sort: sort, folderId: folderId);
  }

  /// Live view of one document.
  Stream<Document?> one(String id) => _repository.watchDocument(id);
}
