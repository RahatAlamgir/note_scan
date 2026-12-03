import '../../../core/utils/result.dart';
import '../../repositories/document_repository.dart';

/// Deletes documents (rows and image files).
class DeleteDocument {
  DeleteDocument(this._repository);

  final DocumentRepository _repository;

  /// Deletes every id; stops at the first failure.
  Future<Result<void>> call(List<String> ids) async {
    for (final id in ids) {
      final result = await _repository.delete(id);
      if (result.isErr) return result;
    }
    return const Result.ok(null);
  }
}
