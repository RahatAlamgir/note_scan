import '../../entities/folder.dart';
import '../../repositories/folder_repository.dart';

/// Live list of folders with document counts.
class GetFolders {
  GetFolders(this._repository);

  final FolderRepository _repository;

  Stream<List<Folder>> call() => _repository.watchFolders();
}
