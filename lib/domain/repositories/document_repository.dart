import '../../core/utils/result.dart';
import '../entities/document.dart';
import '../entities/scan_page.dart';
import '../enums/sort_option.dart';

/// Stores documents and their pages. Implemented in the data layer.
abstract interface class DocumentRepository {
  /// Live list of documents. [query] filters by name (empty = all);
  /// [folderId] limits to one folder (null = every document).
  Stream<List<Document>> watchDocuments({
    String query = '',
    SortOption sort = SortOption.newestFirst,
    String? folderId,
  });

  /// Live view of one document; emits null if it does not exist.
  Stream<Document?> watchDocument(String id);

  Future<Result<Document>> getDocument(String id);

  /// Inserts a new document together with its pages.
  Future<Result<void>> createDocument(Document document);

  Future<Result<void>> rename(String id, String name);

  /// Deletes the document, its pages and its image files.
  Future<Result<void>> delete(String id);

  /// Moves documents into [folderId]; null takes them out of any folder.
  Future<Result<void>> moveToFolder(List<String> documentIds, String? folderId);

  Future<Result<ScanPage>> getPage(String pageId);

  /// Appends pages to the end of the document.
  Future<Result<void>> addPages(String documentId, List<ScanPage> pages);

  /// Saves changed edit parameters or file paths of one page.
  Future<Result<void>> updatePage(ScanPage page);

  Future<Result<void>> deletePage(String pageId);

  /// Sets the page order; [orderedPageIds] lists every page id of the document.
  Future<Result<void>> reorderPages(String documentId, List<String> orderedPageIds);
}
