import 'package:drift/drift.dart';

import 'folders_table.dart';

/// Table `documents`.
@DataClassName('DocumentRow')
class Documents extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  /// Deleting a folder keeps its documents (folder becomes null).
  TextColumn get folderId => text().nullable().references(Folders, #id, onDelete: KeyAction.setNull)();

  @override
  Set<Column> get primaryKey => {id};
}
