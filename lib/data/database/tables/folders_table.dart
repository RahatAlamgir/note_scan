import 'package:drift/drift.dart';

/// Table `folders`.
@DataClassName('FolderRow')
class Folders extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  DateTimeColumn get createdAt => dateTime()();

  /// Parent folder (nested folders are not shown in v1).
  TextColumn get parentId => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
