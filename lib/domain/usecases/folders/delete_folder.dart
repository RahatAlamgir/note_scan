import '../../../core/utils/result.dart';
import '../../repositories/folder_repository.dart';

/// Deletes a folder. Its documents are kept.
class DeleteFolder {
  DeleteFolder(this._repository);

  final FolderRepository _repository;

  Future<Result<void>> call(String id) => _repository.delete(id);
}
