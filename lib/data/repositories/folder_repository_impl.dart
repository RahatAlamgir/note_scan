import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../core/errors/failures.dart';
import '../../core/utils/result.dart';
import '../../domain/entities/folder.dart';
import '../../domain/repositories/folder_repository.dart';
import '../database/app_database.dart';
import '../models/folder_mapper.dart';

/// Drift-backed [FolderRepository].
class FolderRepositoryImpl implements FolderRepository {
  FolderRepositoryImpl(this._db, {DateTime Function()? clock, String Function()? newId})
      : _now = clock ?? DateTime.now,
        _newId = newId ?? (() => const Uuid().v4());

  final AppDatabase _db;
  final DateTime Function() _now;
  final String Function() _newId;

  Future<Result<T>> _guard<T>(Future<T> Function() action) {
    return Result.guard(action, onError: (e) {
      if (e is Failure) return e;
      return DatabaseFailure('Could not save your changes. Please try again.', cause: e);
    });
  }

  @override
  Stream<List<Folder>> watchFolders() {
    return _db.folderDao.watchAll().map((list) => [for (final f in list) FolderMapper.toEntity(f)]);
  }

  @override
  Future<Result<Folder>> create(String name, {String? parentId}) {
    return _guard(() async {
      final folder = Folder(id: _newId(), name: name, createdAt: _now(), parentId: parentId);
      await _db.folderDao.insertFolder(FoldersCompanion.insert(
        id: folder.id,
        name: folder.name,
        createdAt: folder.createdAt,
        parentId: Value(parentId),
      ));
      return folder;
    });
  }

  @override
  Future<Result<void>> rename(String id, String name) => _guard(() => _db.folderDao.rename(id, name));

  @override
  Future<Result<void>> delete(String id) => _guard(() => _db.folderDao.deleteFolder(id));
}
