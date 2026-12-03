import '../../core/errors/failures.dart';
import '../../core/utils/result.dart';
import '../../domain/entities/document.dart';
import '../../domain/entities/scan_page.dart';
import '../../domain/enums/sort_option.dart';
import '../../domain/repositories/document_repository.dart';
import '../../domain/services/storage_service.dart';
import '../database/app_database.dart';
import '../database/daos/document_dao.dart';
import '../models/document_mapper.dart';
import '../models/page_mapper.dart';

/// Drift-backed [DocumentRepository]. Also removes image files when a
/// document or page is deleted.
class DocumentRepositoryImpl implements DocumentRepository {
  DocumentRepositoryImpl(this._db, this._storage, {DateTime Function()? clock}) : _now = clock ?? DateTime.now;

  final AppDatabase _db;
  final StorageService _storage;
  final DateTime Function() _now;

  DocumentDao get _dao => _db.documentDao;

  Future<Result<T>> _guard<T>(Future<T> Function() action) {
    return Result.guard(action, onError: (e) {
      if (e is Failure) return e;
      return DatabaseFailure('Could not save your changes. Please try again.', cause: e);
    });
  }

  @override
  Stream<List<Document>> watchDocuments({String query = '', SortOption sort = SortOption.newestFirst, String? folderId}) {
    return _dao.watchAll(query: query, sort: sort, folderId: folderId).map((list) => [for (final d in list) DocumentMapper.toEntity(d)]);
  }

  @override
  Stream<Document?> watchDocument(String id) {
    return _dao.watchOne(id).map((d) => d == null ? null : DocumentMapper.toEntity(d));
  }

  @override
  Future<Result<Document>> getDocument(String id) async {
    return _guard(() async {
      final data = await _dao.getOne(id);
      if (data == null) throw const NotFoundFailure('This document no longer exists.');
      return DocumentMapper.toEntity(data);
    });
  }

  @override
  Future<Result<void>> createDocument(Document document) {
    return _guard(() => _dao.insertDocument(
          DocumentMapper.toCompanion(document),
          [for (final p in document.pages) PageMapper.toCompanion(p)],
        ));
  }

  @override
  Future<Result<void>> rename(String id, String name) => _guard(() => _dao.rename(id, name, _now()));

  @override
  Future<Result<void>> delete(String id) {
    return _guard(() async {
      await _dao.deleteDocument(id);
      // Files are removed after the rows: a leftover folder is harmless,
      // a row without files would show broken pages.
      await _storage.deleteDocumentDir(id);
    });
  }

  @override
  Future<Result<void>> moveToFolder(List<String> documentIds, String? folderId) {
    return _guard(() => _dao.moveToFolder(documentIds, folderId, _now()));
  }

  @override
  Future<Result<ScanPage>> getPage(String pageId) {
    return _guard(() async {
      final row = await _dao.getPage(pageId);
      if (row == null) throw const NotFoundFailure('This page no longer exists.');
      return PageMapper.toEntity(row);
    });
  }

  @override
  Future<Result<void>> addPages(String documentId, List<ScanPage> pages) {
    return _guard(() async {
      final start = await _dao.pageCountOf(documentId);
      final numbered = [for (var i = 0; i < pages.length; i++) pages[i].copyWith(index: start + i)];
      await _dao.addPages(documentId, [for (final p in numbered) PageMapper.toCompanion(p)], _now());
    });
  }

  @override
  Future<Result<void>> updatePage(ScanPage page) => _guard(() => _dao.updatePage(PageMapper.toRow(page), _now()));

  @override
  Future<Result<void>> deletePage(String pageId) {
    return _guard(() async {
      final row = await _dao.getPage(pageId);
      if (row == null) return;
      await _dao.deletePage(pageId, _now());
      for (final path in {row.originalPath, row.processedPath, row.thumbnailPath}) {
        await _storage.deleteFile(path);
      }
    });
  }

  @override
  Future<Result<void>> reorderPages(String documentId, List<String> orderedPageIds) {
    return _guard(() => _dao.reorderPages(documentId, orderedPageIds, _now()));
  }
}
