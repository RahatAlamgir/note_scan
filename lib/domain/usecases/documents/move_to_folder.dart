import '../../../core/utils/result.dart';
import '../../repositories/document_repository.dart';

/// Moves documents into a folder (or out of any folder when null).
class MoveToFolder {
  MoveToFolder(this._repository);

  final DocumentRepository _repository;

  Future<Result<void>> call(List<String> documentIds, String? folderId) => _repository.moveToFolder(documentIds, folderId);
}
