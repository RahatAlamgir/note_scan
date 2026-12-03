import 'package:drift/drift.dart';

import '../../../domain/enums/sort_option.dart';
import '../app_database.dart';
import '../tables/documents_table.dart';
import '../tables/pages_table.dart';
import '../tables/tags_table.dart';

part 'document_dao.g.dart';

/// A document row with its page rows (sorted by page index) and tag names.
class DocumentWithPages {
  const DocumentWithPages(this.document, this.pages, this.tags);

  final DocumentRow document;
  final List<PageRow> pages;
  final List<String> tags;
}

/// Queries for documents, pages and tags.
@DriftAccessor(tables: [Documents, Pages, Tags, DocumentTags])
class DocumentDao extends DatabaseAccessor<AppDatabase> with _$DocumentDaoMixin {
  DocumentDao(super.db);

  static const _escape = r'\';

  static String _likePattern(String text) {
    final escaped = text.replaceAll(r'\', r'\\').replaceAll('%', r'\%').replaceAll('_', r'\_');
    return '%$escaped%';
  }

  /// Documents joined with their pages. Re-emits when documents or pages change.
  JoinedSelectStatement<HasResultSet, dynamic> _joined() {
    return select(documents).join([leftOuterJoin(pages, pages.documentId.equalsExp(documents.id))]);
  }

  /// Live list. [query] matches the name or a tag; [folderId] limits to a folder.
  Stream<List<DocumentWithPages>> watchAll({
    String query = '',
    SortOption sort = SortOption.newestFirst,
    String? folderId,
  }) {
    final join = _joined();
    final conditions = <Expression<bool>>[];
    if (folderId != null) conditions.add(documents.folderId.equals(folderId));
    final q = query.trim();
    if (q.isNotEmpty) {
      final pattern = _likePattern(q);
      final taggedIds = selectOnly(documentTags).join([innerJoin(tags, tags.id.equalsExp(documentTags.tagId))])
        ..addColumns([documentTags.documentId])
        ..where(tags.name.like(pattern, escapeChar: _escape));
      conditions.add(documents.name.like(pattern, escapeChar: _escape) | documents.id.isInQuery(taggedIds));
    }
    if (conditions.isNotEmpty) join.where(conditions.reduce((a, b) => a & b));

    final primary = switch (sort) {
      SortOption.newestFirst || SortOption.pageCount => OrderingTerm.desc(documents.createdAt),
      SortOption.oldestFirst => OrderingTerm.asc(documents.createdAt),
      SortOption.nameAz => OrderingTerm.asc(documents.name.lower()),
    };
    join.orderBy([primary, OrderingTerm.asc(pages.pageIndex)]);

    return join.watch().asyncMap((rows) async {
      final list = await _group(rows);
      if (sort == SortOption.pageCount) {
        // Stable: more pages first, ties keep the "newest first" order.
        final indexed = list.asMap().entries.toList()
          ..sort((a, b) {
            final byPages = b.value.pages.length.compareTo(a.value.pages.length);
            return byPages != 0 ? byPages : a.key.compareTo(b.key);
          });
        return [for (final e in indexed) e.value];
      }
      return list;
    });
  }

  /// Live view of one document (null when it does not exist).
  Stream<DocumentWithPages?> watchOne(String id) {
    final join = _joined()
      ..where(documents.id.equals(id))
      ..orderBy([OrderingTerm.asc(pages.pageIndex)]);
    return join.watch().asyncMap((rows) async {
      final list = await _group(rows);
      return list.isEmpty ? null : list.first;
    });
  }

  Future<DocumentWithPages?> getOne(String id) => watchOne(id).first;

  /// Turns joined rows into documents, keeping the row order.
  Future<List<DocumentWithPages>> _group(List<TypedResult> rows) async {
    final docs = <String, DocumentRow>{};
    final pagesById = <String, List<PageRow>>{};
    for (final row in rows) {
      final doc = row.readTable(documents);
      docs.putIfAbsent(doc.id, () => doc);
      final page = row.readTableOrNull(pages);
      final list = pagesById.putIfAbsent(doc.id, () => []);
      if (page != null) list.add(page);
    }
    final tagsById = await _tagsFor(docs.keys.toList());
    return [
      for (final doc in docs.values) DocumentWithPages(doc, pagesById[doc.id] ?? const [], tagsById[doc.id] ?? const []),
    ];
  }

  Future<Map<String, List<String>>> _tagsFor(List<String> documentIds) async {
    if (documentIds.isEmpty) return {};
    final query = select(documentTags).join([innerJoin(tags, tags.id.equalsExp(documentTags.tagId))])
      ..where(documentTags.documentId.isIn(documentIds))
      ..orderBy([OrderingTerm.asc(tags.name)]);
    final result = <String, List<String>>{};
    for (final row in await query.get()) {
      result.putIfAbsent(row.readTable(documentTags).documentId, () => []).add(row.readTable(tags).name);
    }
    return result;
  }

  /// Inserts a document and its pages in one transaction.
  Future<void> insertDocument(DocumentsCompanion document, List<PagesCompanion> pageRows) {
    return transaction(() async {
      await into(documents).insert(document);
      await batch((b) => b.insertAll(pages, pageRows));
    });
  }

  Future<void> rename(String id, String name, DateTime now) {
    return (update(documents)..where((d) => d.id.equals(id))).write(DocumentsCompanion(name: Value(name), updatedAt: Value(now)));
  }

  Future<void> deleteDocument(String id) => (delete(documents)..where((d) => d.id.equals(id))).go();

  Future<void> moveToFolder(List<String> ids, String? folderId, DateTime now) {
    return (update(documents)..where((d) => d.id.isIn(ids))).write(DocumentsCompanion(folderId: Value(folderId), updatedAt: Value(now)));
  }

  Future<PageRow?> getPage(String pageId) => (select(pages)..where((p) => p.id.equals(pageId))).getSingleOrNull();

  Future<int> pageCountOf(String documentId) async {
    final count = pages.id.count();
    final q = selectOnly(pages)
      ..addColumns([count])
      ..where(pages.documentId.equals(documentId));
    return (await q.getSingle()).read(count) ?? 0;
  }

  /// Adds pages after the existing ones.
  Future<void> addPages(String documentId, List<PagesCompanion> rows, DateTime now) {
    return transaction(() async {
      await batch((b) => b.insertAll(pages, rows));
      await _touch(documentId, now);
    });
  }

  Future<void> updatePage(PageRow row, DateTime now) {
    return transaction(() async {
      await update(pages).replace(row);
      await _touch(row.documentId, now);
    });
  }

  /// Deletes one page and closes the gap in the page numbers.
  Future<void> deletePage(String pageId, DateTime now) {
    return transaction(() async {
      final page = await getPage(pageId);
      if (page == null) return;
      await (delete(pages)..where((p) => p.id.equals(pageId))).go();
      final rest = await (select(pages)
            ..where((p) => p.documentId.equals(page.documentId))
            ..orderBy([(p) => OrderingTerm.asc(p.pageIndex)]))
          .get();
      for (var i = 0; i < rest.length; i++) {
        await (update(pages)..where((p) => p.id.equals(rest[i].id))).write(PagesCompanion(pageIndex: Value(i)));
      }
      await _touch(page.documentId, now);
    });
  }

  /// Sets the page order from a list of page ids.
  Future<void> reorderPages(String documentId, List<String> orderedIds, DateTime now) {
    return transaction(() async {
      for (var i = 0; i < orderedIds.length; i++) {
        await (update(pages)..where((p) => p.id.equals(orderedIds[i]) & p.documentId.equals(documentId))).write(PagesCompanion(pageIndex: Value(i)));
      }
      await _touch(documentId, now);
    });
  }

  /// Replaces the tags of a document (creating tags that do not exist yet).
  Future<void> setTags(String documentId, List<String> names, String Function() newId) {
    return transaction(() async {
      await (delete(documentTags)..where((t) => t.documentId.equals(documentId))).go();
      for (final name in names.map((n) => n.trim()).where((n) => n.isNotEmpty).toSet()) {
        final existing = await (select(tags)..where((t) => t.name.equals(name))).getSingleOrNull();
        final tagId = existing?.id ?? newId();
        if (existing == null) await into(tags).insert(TagsCompanion.insert(id: tagId, name: name));
        await into(documentTags).insert(DocumentTagsCompanion.insert(documentId: documentId, tagId: tagId));
      }
    });
  }

  Future<void> _touch(String documentId, DateTime now) {
    return (update(documents)..where((d) => d.id.equals(documentId))).write(DocumentsCompanion(updatedAt: Value(now)));
  }
}
