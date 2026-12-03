import '../../domain/entities/folder.dart';
import '../database/daos/folder_dao.dart';

/// Converts between database folder rows and the domain [Folder].
abstract final class FolderMapper {
  static Folder toEntity(FolderWithCount data) {
    return Folder(
      id: data.folder.id,
      name: data.folder.name,
      createdAt: data.folder.createdAt,
      parentId: data.folder.parentId,
      documentCount: data.documentCount,
    );
  }
}
