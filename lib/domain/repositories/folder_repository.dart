import '../../core/utils/result.dart';
import '../entities/folder.dart';

/// Stores folders. Implemented in the data layer.
abstract interface class FolderRepository {
  /// Live list of folders with their document counts.
  Stream<List<Folder>> watchFolders();

  Future<Result<Folder>> create(String name, {String? parentId});

  Future<Result<void>> rename(String id, String name);

  /// Deletes the folder; its documents stay and become "not in a folder".
  Future<Result<void>> delete(String id);
}
