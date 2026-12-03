import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/documents_table.dart';
import '../tables/folders_table.dart';

part 'folder_dao.g.dart';

/// A folder row with the number of documents inside.
class FolderWithCount {
  const FolderWithCount(this.folder, this.documentCount);

  final FolderRow folder;
  final int documentCount;
}

/// Queries for folders.
@DriftAccessor(tables: [Folders, Documents])
class FolderDao extends DatabaseAccessor<AppDatabase> with _$FolderDaoMixin {
  FolderDao(super.db);

  /// Live list of folders (A-Z) with document counts.
  Stream<List<FolderWithCount>> watchAll() {
    final count = documents.id.count();
    final query = select(folders).join([leftOuterJoin(documents, documents.folderId.equalsExp(folders.id))])
      ..addColumns([count])
      ..groupBy([folders.id])
      ..orderBy([OrderingTerm.asc(folders.name.lower())]);
    return query.watch().map((rows) => [
          for (final r in rows) FolderWithCount(r.readTable(folders), r.read(count) ?? 0),
        ]);
  }

  Future<FolderRow?> getOne(String id) => (select(folders)..where((f) => f.id.equals(id))).getSingleOrNull();

  Future<void> insertFolder(FoldersCompanion folder) => into(folders).insert(folder);

  Future<void> rename(String id, String name) {
    return (update(folders)..where((f) => f.id.equals(id))).write(FoldersCompanion(name: Value(name)));
  }

  Future<void> deleteFolder(String id) => (delete(folders)..where((f) => f.id.equals(id))).go();
}
