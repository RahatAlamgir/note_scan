import 'package:note_scan/domain/entities/document.dart';
import 'package:note_scan/domain/entities/scan_page.dart';

/// Builders for test data.
abstract final class Sample {
  static final DateTime day = DateTime(2026, 12, 3, 10);

  static ScanPage page(String id, {String documentId = 'doc-1', int index = 0}) {
    return ScanPage(
      id: id,
      documentId: documentId,
      index: index,
      originalPath: '/scans/$documentId/original_$id.jpg',
      processedPath: '/scans/$documentId/processed_$id.jpg',
      thumbnailPath: '/scans/$documentId/thumb_$id.jpg',
    );
  }

  static Document document({
    String id = 'doc-1',
    String name = 'Math Notes',
    int pageCount = 2,
    DateTime? createdAt,
    String? folderId,
  }) {
    final created = createdAt ?? day;
    return Document(
      id: id,
      name: name,
      createdAt: created,
      updatedAt: created,
      folderId: folderId,
      pages: [for (var i = 0; i < pageCount; i++) page('$id-p$i', documentId: id, index: i)],
    );
  }
}
