import '../../../core/errors/failures.dart';
import '../../../core/utils/result.dart';
import '../../entities/folder.dart';
import '../../repositories/folder_repository.dart';

/// Creates a folder. The name cannot be empty.
class CreateFolder {
  CreateFolder(this._repository);

  final FolderRepository _repository;

  Future<Result<Folder>> call(String name, {String? parentId}) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return const Result.err(ValidationFailure('Please type a folder name.'));
    return _repository.create(trimmed, parentId: parentId);
  }
}
