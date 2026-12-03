import 'package:flutter_test/flutter_test.dart';
import 'package:note_scan/core/utils/file_utils.dart';
import 'package:note_scan/domain/entities/crop_quad.dart';
import 'package:note_scan/domain/entities/export_options.dart';

import '../helpers/sample_data.dart';

void main() {
  group('CropQuad', () {
    test('full is detected and round-trips through a list', () {
      expect(CropQuad.full.isFull, isTrue);
      const quad = CropQuad(
        topLeft: NormalizedPoint(0.1, 0.1),
        topRight: NormalizedPoint(0.9, 0.12),
        bottomRight: NormalizedPoint(0.88, 0.9),
        bottomLeft: NormalizedPoint(0.08, 0.92),
      );
      expect(quad.isFull, isFalse);
      expect(CropQuad.fromList(quad.toList()), quad);
      expect(CropQuad.fromList([1, 2, 3]), isNull);
    });
  });

  group('PageRange', () {
    test('contains includes both ends', () {
      const r = PageRange(2, 4);
      expect([1, 2, 3, 4, 5].where(r.contains), [2, 3, 4]);
      expect(const PageRange.single(3).contains(3), isTrue);
    });
  });

  group('Document', () {
    test('page count and cover come from the pages', () {
      final doc = Sample.document(pageCount: 3);
      expect(doc.pageCount, 3);
      expect(doc.coverThumbnailPath, doc.pages.first.thumbnailPath);
      expect(Sample.document(pageCount: 0).coverThumbnailPath, isNull);
    });

    test('copyWith can clear the folder', () {
      final doc = Sample.document(folderId: 'f1');
      expect(doc.copyWith(clearFolder: true).folderId, isNull);
      expect(doc.copyWith(name: 'New').folderId, 'f1');
    });
  });

  group('FileUtils', () {
    test('extension, safe name and sizes', () {
      expect(FileUtils.extensionOf(r'C:\a\b\Photo.JPG'), 'jpg');
      expect(FileUtils.extensionOf('/a/b/noext'), '');
      expect(FileUtils.safeName('a/b:c*'), 'a_b_c_');
      expect(FileUtils.safeName('  '), 'document');
      expect(FileUtils.formatBytes(512), '512 B');
      expect(FileUtils.formatBytes(2 * 1024 * 1024 + 400 * 1024), '2.4 MB');
    });
  });
}
