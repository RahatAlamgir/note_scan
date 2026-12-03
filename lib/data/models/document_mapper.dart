import 'package:drift/drift.dart';

import '../../domain/entities/document.dart';
import '../database/app_database.dart';
import '../database/daos/document_dao.dart';
import 'page_mapper.dart';

/// Converts between database document rows and the domain [Document].
abstract final class DocumentMapper {
  static Document toEntity(DocumentWithPages data) {
    final row = data.document;
    return Document(
      id: row.id,
      name: row.name,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
      folderId: row.folderId,
      pages: [for (final p in data.pages) PageMapper.toEntity(p)],
      tags: data.tags,
    );
  }

  static DocumentsCompanion toCompanion(Document doc) {
    return DocumentsCompanion.insert(
      id: doc.id,
      name: doc.name,
      createdAt: doc.createdAt,
      updatedAt: doc.updatedAt,
      folderId: Value(doc.folderId),
    );
  }
}
