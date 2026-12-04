import 'package:drift/drift.dart';

import '../../domain/entities/crop_quad.dart';
import '../../domain/entities/scan_page.dart';
import '../database/app_database.dart';

/// Converts between database page rows and the domain [ScanPage].
abstract final class PageMapper {
  static ScanPage toEntity(PageRow row) {
    return ScanPage(
      id: row.id,
      documentId: row.documentId,
      index: row.pageIndex,
      originalPath: row.originalPath,
      processedPath: row.processedPath,
      thumbnailPath: row.thumbnailPath,
      filter: row.filter,
      filterAmount: row.filterAmount,
      rotation: row.rotation,
      crop: _decodeCrop(row.crop),
    );
  }

  static PageRow toRow(ScanPage page) {
    return PageRow(
      id: page.id,
      documentId: page.documentId,
      pageIndex: page.index,
      originalPath: page.originalPath,
      processedPath: page.processedPath,
      thumbnailPath: page.thumbnailPath,
      filter: page.filter,
      filterAmount: page.filterAmount,
      rotation: page.rotation,
      crop: _encodeCrop(page.crop),
    );
  }

  static PagesCompanion toCompanion(ScanPage page) {
    return PagesCompanion.insert(
      id: page.id,
      documentId: page.documentId,
      pageIndex: page.index,
      originalPath: page.originalPath,
      processedPath: page.processedPath,
      thumbnailPath: page.thumbnailPath,
      filter: Value(page.filter),
      filterAmount: Value(page.filterAmount),
      rotation: Value(page.rotation),
      crop: Value(_encodeCrop(page.crop)),
    );
  }

  /// "x0,y0,...,x3,y3"; null for the whole page.
  static String? _encodeCrop(CropQuad crop) => crop.isFull ? null : crop.toList().join(',');

  static CropQuad _decodeCrop(String? text) {
    if (text == null || text.isEmpty) return CropQuad.full;
    final values = text.split(',').map(double.tryParse).toList();
    if (values.any((v) => v == null)) return CropQuad.full;
    return CropQuad.fromList(values.cast<double>()) ?? CropQuad.full;
  }
}
