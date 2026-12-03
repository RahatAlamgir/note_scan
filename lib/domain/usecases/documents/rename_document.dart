import '../../../core/errors/failures.dart';
import '../../../core/utils/result.dart';
import '../../repositories/document_repository.dart';

/// Renames a document. The name cannot be empty.
class RenameDocument {
  RenameDocument(this._repository);

  final DocumentRepository _repository;

  Future<Result<void>> call(String id, String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return const Result.err(ValidationFailure('Please type a name.'));
    return _repository.rename(id, trimmed);
  }
}
