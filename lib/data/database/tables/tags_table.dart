import 'package:drift/drift.dart';

import 'documents_table.dart';

/// Table `tags` (labels a document can have).
@DataClassName('TagRow')
class Tags extends Table {
  TextColumn get id => text()();
  TextColumn get name => text().unique()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Table `document_tags` (links documents and tags).
@DataClassName('DocumentTagRow')
class DocumentTags extends Table {
  TextColumn get documentId => text().references(Documents, #id, onDelete: KeyAction.cascade)();
  TextColumn get tagId => text().references(Tags, #id, onDelete: KeyAction.cascade)();

  @override
  Set<Column> get primaryKey => {documentId, tagId};
}
