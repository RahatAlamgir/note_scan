import '../../entities/document.dart';
import '../../enums/sort_option.dart';
import '../../repositories/document_repository.dart';

/// Live list of documents whose name or tag matches [query].
class SearchDocuments {
  SearchDocuments(this._repository);

  final DocumentRepository _repository;

  Stream<List<Document>> call(String query, {SortOption sort = SortOption.newestFirst}) {
    return _repository.watchDocuments(query: query, sort: sort);
  }
}
